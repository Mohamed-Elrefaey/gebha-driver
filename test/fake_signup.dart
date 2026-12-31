import 'dart:async';

import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/photos/photo_camera.dart';
import 'package:gebha_driver/core/photos/photo_uploader.dart';
import 'package:gebha_driver/features/signup/data/repo/signup_photo_data_source_imp.dart';
import 'package:gebha_driver/features/signup/data/repo/signup_repo_imp.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/domain/repo/signup_data_source_interface.dart';
import 'package:gebha_driver/features/signup/domain/use_case/save_name_use_case.dart';
import 'package:gebha_driver/features/signup/domain/use_case/save_plate_number_use_case.dart';
import 'package:gebha_driver/features/signup/domain/use_case/save_step_use_case.dart';
import 'package:gebha_driver/features/signup/domain/use_case/save_vehicle_use_case.dart';
import 'package:gebha_driver/features/signup/domain/use_case/submit_application_use_case.dart';
import 'package:gebha_driver/features/signup/domain/use_case/take_lost_photo_use_case.dart';
import 'package:gebha_driver/features/signup/domain/use_case/take_photo_use_case.dart';
import 'package:gebha_driver/features/signup/domain/use_case/upload_photo_use_case.dart';
import 'package:gebha_driver/features/signup/domain/use_case/watch_application_use_case.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/save_draft_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/signup_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/signup_photos_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/submit_application_cubit.dart';

const String driverId = 'driver-1';

/// Holds `drivers/{uid}` as the server does, and sends every change.
class FakeSignupDataSource implements SignupDataSource {
  final _changes = StreamController<void>.broadcast(sync: true);

  ApplicationStatus status = ApplicationStatus.draft;
  SignupStep? step;
  String? name;
  DriverVehicle? vehicle;
  String? plateNumber;
  Map<DriverDocument, UploadedDocument> documents = {};
  DateTime? reviewedAt;
  ApplicationRejection? rejection;
  String accountName = 'محمد';

  /// Thrown by the next reads and writes when not null.
  Object? error;

  /// Thrown by [submit] when not null.
  Object? submitError;
  bool answers = true;
  int submits = 0;

  void addDocuments(Iterable<DriverDocument> kinds, {DateTime? uploadedAt}) {
    for (final kind in kinds) {
      documents[kind] = UploadedDocument(
        path: 'old/${kind.name}',
        uploadedAt: uploadedAt,
      );
    }
  }

  DriverApplication get _application => DriverApplication(
    accountName: accountName,
    phone: '+201001234567',
    status: status,
    step: step,
    name: name,
    vehicle: vehicle,
    plateNumber: plateNumber,
    documents: {...documents},
    reviewedAt: reviewedAt,
    rejection: rejection,
  );

  @override
  String get userId => driverId;

  @override
  Stream<DriverApplication> watchApplication() async* {
    if (!answers) await Completer<void>().future;
    if (error case final error?) throw error;
    yield _application;
    yield* _changes.stream.map((_) => _application);
  }

  Future<void> _write(void Function() change) async {
    if (error case final error?) throw error;
    change();
    _changes.add(null);
  }

  @override
  Future<void> saveStep(SignupStep step) => _write(() => this.step = step);

  @override
  Future<void> saveName(String name) => _write(() => this.name = name);

  @override
  Future<void> saveVehicle(DriverVehicle vehicle) => _write(() {
    this.vehicle = vehicle;
    plateNumber = null;
    documents
      ..remove(DriverDocument.license)
      ..remove(DriverDocument.vehiclePhoto);
  });

  @override
  Future<void> savePlateNumber(String plateNumber) =>
      _write(() => this.plateNumber = plateNumber);

  @override
  Future<void> saveDocument(DriverDocument document, String path) =>
      _write(() => documents[document] = UploadedDocument(path: path));

  @override
  Future<void> submit() async {
    submits++;
    if (submitError case final error?) throw error;
    await _write(() => status = ApplicationStatus.pending);
  }
}

class FakePhotoCamera implements PhotoCamera {
  /// What was asked for, true for a selfie.
  final List<bool> taken = [];
  bool isCancelled = false;
  Object? error;
  String? lost;

  @override
  Future<String?> take({bool isSelfie = false}) async {
    if (error case final error?) throw error;
    if (isCancelled) return null;
    taken.add(isSelfie);
    return 'photo-${taken.length}.jpg';
  }

  /// What was asked for, true for the gallery.
  final List<bool> profilePhotos = [];

  @override
  Future<String?> takeProfilePhoto({required bool fromGallery}) async {
    if (error case final error?) throw error;
    profilePhotos.add(fromGallery);
    return 'profile.jpg';
  }

  @override
  Future<String?> pick() async => null;

  @override
  Future<String?> takeLost() async => lost;
}

class FakePhotoUploader implements PhotoUploader {
  /// The file and its path in Storage, also when the upload failed.
  final List<(String, String)> uploads = [];
  Object? error;

  /// Holds the uploads at 40% until it completes.
  Completer<void>? gate;

  @override
  Future<void> upload({
    required String filePath,
    required String storagePath,
    void Function(double progress)? onProgress,
  }) async {
    uploads.add((filePath, storagePath));
    onProgress?.call(0.4);
    await gate?.future;
    if (error case final error?) throw error;
    onProgress?.call(1);
  }

  final List<String> deleted = [];

  @override
  Future<void> delete(String storagePath) async => deleted.add(storagePath);
}

/// The signup on fakes of the camera and of Firebase.
class SignupHarness {
  SignupHarness() {
    final repo = SignupRepoImpl(
      data,
      DeviceSignupPhotoDataSource(camera, uploader),
    );
    serviceLocator
      ..registerFactory(
        () => SignupCubit(WatchApplicationUseCase(repo), SaveStepUseCase(repo)),
      )
      ..registerFactory(
        () => SignupPhotosCubit(
          TakePhotoUseCase(repo),
          TakeLostPhotoUseCase(repo),
          UploadPhotoUseCase(repo),
        ),
      )
      ..registerFactory(
        () => SaveDraftCubit(
          SaveNameUseCase(repo),
          SaveVehicleUseCase(repo),
          SavePlateNumberUseCase(repo),
        ),
      )
      ..registerFactory(
        () => SubmitApplicationCubit(SubmitApplicationUseCase(repo)),
      );
  }

  final FakeSignupDataSource data = FakeSignupDataSource();
  final FakePhotoCamera camera = FakePhotoCamera();
  final FakePhotoUploader uploader = FakePhotoUploader();
}
