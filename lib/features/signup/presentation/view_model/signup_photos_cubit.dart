import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/domain/entities/photo_upload.dart';
import 'package:gebha_driver/features/signup/domain/use_case/take_lost_photo_use_case.dart';
import 'package:gebha_driver/features/signup/domain/use_case/take_photo_use_case.dart';
import 'package:gebha_driver/features/signup/domain/use_case/upload_photo_use_case.dart';
import 'package:injectable/injectable.dart';

/// The photos taken since the screen opened, each uploaded on its own. The
/// state is null until the first one.
@injectable
class SignupPhotosCubit
    extends Cubit<BaseState<Map<DriverDocument, PhotoUpload>>?> {
  SignupPhotosCubit(this._takePhoto, this._takeLostPhoto, this._uploadPhoto)
    : super(null);

  final TakePhotoUseCase _takePhoto;
  final TakeLostPhotoUseCase _takeLostPhoto;
  final UploadPhotoUseCase _uploadPhoto;

  bool _isCameraOpen = false;

  Map<DriverDocument, PhotoUpload> get photos => switch (state) {
    SuccessState(:final data) => data,
    _ => const {},
  };

  bool _isUploading(DriverDocument document) =>
      photos[document]?.isUploading ?? false;

  /// Opens the camera, then uploads the photo.
  Future<void> take(DriverDocument document) async {
    if (_isCameraOpen || _isUploading(document)) return;
    _isCameraOpen = true;
    final result = await _takePhoto(document);
    _isCameraOpen = false;
    if (isClosed) return;
    switch (result) {
      case Success(data: null):
        break;
      case Success(data: final filePath?):
        await _upload(document, filePath);
      case AppError(:final messageError):
        _set(document, PhotoUpload(error: messageError));
    }
  }

  /// Uploads the photo of [document] that failed, without taking it again.
  Future<void> retry(DriverDocument document) async {
    final filePath = photos[document]?.filePath;
    if (filePath == null || _isUploading(document)) return;
    await _upload(document, filePath);
  }

  /// Goes on with the photo that was taken when Android closed the app, if
  /// [application] still takes it.
  Future<void> recover(DriverApplication application) async {
    final result = await _takeLostPhoto();
    if (isClosed) return;
    if (result case Success(data: (final document, final filePath))
        when application.canEdit(document) &&
            application.neededDocuments.contains(document)) {
      await _upload(document, filePath);
    }
  }

  /// Drops the photos of a vehicle that is not used any more.
  void forgetVehicle() => emit(
    SuccessState({
      for (final MapEntry(:key, :value) in photos.entries)
        if (key.step != SignupStep.vehicleDocs) key: value,
    }),
  );

  Future<void> _upload(DriverDocument document, String filePath) async {
    _set(document, PhotoUpload(filePath: filePath, progress: 0));
    final result = await _uploadPhoto(
      document,
      filePath,
      onProgress: (progress) {
        // A late event must not bring back an upload that has ended.
        if (isClosed || !_isUploading(document)) return;
        _set(document, PhotoUpload(filePath: filePath, progress: progress));
      },
    );
    if (isClosed) return;
    _set(
      document,
      PhotoUpload(
        filePath: filePath,
        error: switch (result) {
          Success() => null,
          AppError(:final messageError) => messageError,
        },
      ),
    );
  }

  void _set(DriverDocument document, PhotoUpload photo) =>
      emit(SuccessState({...photos, document: photo}));
}
