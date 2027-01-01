import 'dart:async';

import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/features/fleet/domain/entities/fleet_driver.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_code_repo_interface.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_repo_interface.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_work_repo_interface.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/cancel_return_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/forget_shift_work_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/get_waiting_shift_work_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/send_shift_work_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/sign_in_with_shift_code_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/start_return_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/watch_fleet_driver_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/watch_fleet_enabled_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/watch_session_ends_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/watch_shift_use_case.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/fleet_driver_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/fleet_enabled_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_code_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_work_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/vehicle_return_cubit.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';

import 'package:gebha_driver/features/tracking/domain/repo/tracking_repo_interface.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/check_location_access_use_case.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/get_position_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_form.dart';
import 'package:gebha_driver/features/fleet/domain/repo/vehicle_form_repo_interface.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/add_shift_work_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/open_vehicle_form_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/save_vehicle_form_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/take_vehicle_photo_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/take_lost_vehicle_photo_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/watch_shift_work_use_case.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/submit_vehicle_form_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/vehicle_form_cubit.dart';

import 'fakes.dart';

/// Closed unless a test opens it, as in production now.
class FakeShiftCodeRepo implements ShiftCodeRepo {
  FakeShiftCodeRepo(this._session);

  static const String rightCode = 'ABCD2345';

  final FakeSession _session;

  ResultApi<bool> enabled = const Success(false);
  String? error;
  final List<String> codes = [];

  @override
  Stream<ResultApi<bool>> watchEnabled() => Stream.value(enabled);

  @override
  Future<ResultApi<void>> signIn(String code) async {
    codes.add(code);
    if (error case final error?) return AppError(error);
    if (code != rightCode) return const AppError('الكود مش شغال');
    _session
      ..access = AccountAccess.newUser
      ..onServer = AccountAccess.fleetDriver;
    return const Success(null);
  }
}

const vehicle = ShiftVehicle(
  type: DriverVehicle.motorcycle,
  model: 'هوندا 150',
  plateNumber: 'أ ب ج 1234',
);

/// An active shift unless a test changes it. The server sends each change.
class FakeShiftRepo implements ShiftRepo {
  ResultApi<Shift>? shift = Success(shiftIn(ShiftStatus.active));
  ResultApi<FleetDriver>? driver = Success(
    FleetDriver(phone: '00201001234567', licenseExpiry: DateTime(2028, 5, 1)),
  );
  final _changes = StreamController<void>.broadcast(sync: true);
  final ends = StreamController<DateTime>.broadcast(sync: true);

  /// Keeps the next action waiting when not null.
  Completer<void>? gate;
  ResultApi<void> answer = const Success(null);
  final List<String> actions = [];

  static Shift shiftIn(ShiftStatus status, {bool isMySession = true}) => Shift(
    id: 's1',
    status: status,
    driverName: 'محمد أحمد',
    vehicle: vehicle,
    isMySession: isMySession,
    lastOdometerKm: 44700,
    startKm: status == ShiftStatus.awaitingPickup ? null : 44710,
    startedAt: status == ShiftStatus.awaitingPickup
        ? null
        : DateTime(2027, 1, 1, 9),
  );

  void send(ResultApi<Shift> shift) {
    this.shift = shift;
    _changes.add(null);
  }

  void move(ShiftStatus status) => send(Success(shiftIn(status)));

  @override
  Stream<ResultApi<Shift>> watchShift() => Stream.multi((controller) {
    void send() {
      if (shift case final shift?) controller.add(shift);
    }

    send();
    final subscription = _changes.stream.listen((_) => send());
    controller.onCancel = subscription.cancel;
  });

  @override
  Stream<ResultApi<FleetDriver>> watchDriver() => switch (driver) {
    final driver? => Stream.value(driver),
    null => StreamController<ResultApi<FleetDriver>>().stream,
  };

  @override
  Stream<DateTime> get sessionEnds => ends.stream;

  @override
  Future<ResultApi<void>> startReturn() =>
      _act('startReturn', ShiftStatus.returning);

  @override
  Future<ResultApi<void>> cancelReturn() =>
      _act('cancelReturn', ShiftStatus.active);

  Future<ResultApi<void>> _act(String action, ShiftStatus next) async {
    actions.add(action);
    await gate?.future;
    if (answer is Success) move(next);
    return answer;
  }
}

/// Nothing waits unless a test puts it there.
class FakeShiftWorkRepo implements ShiftWorkRepo {
  ShiftWork? waiting;

  /// What the next tries answer with. The work arrives when this is empty.
  final List<ResultApi<ShiftWork?>> answers = [];
  int sends = 0;
  int forgets = 0;

  final _changes = StreamController<ShiftWork?>.broadcast();

  @override
  Stream<ShiftWork?> get changes => _changes.stream;

  /// Every form that was confirmed.
  final List<ShiftWork> added = [];
  String? addError;
  final List<ShiftStage> discarded = [];

  void change(ShiftWork? work) => _changes.add(waiting = work);

  @override
  Future<ResultApi<ShiftWork>> add({
    required ShiftStage stage,
    required int odometerKm,
    required FuelLevel fuel,
    required List<ShiftPhoto> photos,
    bool confirmedJump = false,
  }) async {
    if (addError case final error?) return AppError(error);
    final work = ShiftWork(
      requestId: 'r${added.length}',
      shiftId: 's1',
      stage: stage,
      odometerKm: odometerKm,
      fuel: fuel,
      takenAt: DateTime(2027),
      photos: photos,
      confirmedJump: confirmedJump,
    );
    added.add(work);
    change(work);
    return Success(work);
  }

  @override
  Future<ResultApi<void>> discard(ShiftStage stage) async {
    discarded.add(stage);
    return const Success(null);
  }

  @override
  Future<ResultApi<ShiftWork?>> getWaiting() async => Success(waiting);

  @override
  Future<ResultApi<ShiftWork?>> send() async {
    sends++;
    if (answers.isNotEmpty) return answers.removeAt(0);
    waiting = null;
    return const Success(null);
  }

  @override
  Future<ResultApi<void>> forget() async {
    forgets++;
    waiting = null;
    return const Success(null);
  }
}

/// Keeps the form in memory. The camera always gives a photo unless a test
/// changes it.
class FakeVehicleFormRepo implements VehicleFormRepo {
  final Map<ShiftStage, VehicleForm> forms = {};
  final List<ShiftPhotoKind> taken = [];

  /// What the camera answers with instead of a photo.
  ResultApi<ShiftPhoto?>? camera;
  ShiftPhoto? lost;

  /// Fails the saves when not null.
  String? saveError;

  /// A form with nothing missing.
  static VehicleForm filled(ShiftStage stage) => VehicleForm(
    shiftId: 's1',
    stage: stage,
    folder: 'folder',
    odometerKm: 44710,
    fuel: FuelLevel.half,
    photos: [for (final kind in stage.photos) photoOf(kind)],
  );

  static ShiftPhoto photoOf(ShiftPhotoKind kind, {String id = ''}) =>
      ShiftPhoto(
        id: '${kind.name}$id',
        kind: kind,
        file: '${kind.name}$id.jpg',
        takenAt: DateTime(2027, 1, 1, 9),
      );

  @override
  Future<ResultApi<VehicleForm>> open(ShiftStage stage) async => Success(
    forms[stage] ?? VehicleForm(shiftId: 's1', stage: stage, folder: 'folder'),
  );

  @override
  Future<ResultApi<void>> save(VehicleForm form) async {
    if (saveError case final error?) return AppError(error);
    forms[form.stage] = form;
    return const Success(null);
  }

  @override
  Future<ResultApi<ShiftPhoto?>> takePhoto(
    ShiftStage stage,
    ShiftPhotoKind kind,
  ) async {
    taken.add(kind);
    return camera ?? Success(photoOf(kind, id: '${taken.length}'));
  }

  @override
  Future<ResultApi<ShiftPhoto?>> takeLostPhoto(ShiftStage stage) async {
    final photo = lost;
    lost = null;
    return Success(photo);
  }
}

void registerFleet(
  Session session,
  FakeShiftCodeRepo codes,
  FakeShiftRepo shifts,
  FakeShiftWorkRepo work,
  FakeVehicleFormRepo forms,
  TrackingRepo tracking,
) {
  serviceLocator
    ..registerFactory(() => ForgetShiftWorkUseCase(work))
    ..registerFactory(
      () => ShiftWorkCubit(
        GetWaitingShiftWorkUseCase(work),
        SendShiftWorkUseCase(work),
        WatchShiftWorkUseCase(work),
      ),
    )
    ..registerFactory(() => SubmitVehicleFormCubit(AddShiftWorkUseCase(work)))
    ..registerFactory(
      () => VehicleFormCubit(
        OpenVehicleFormUseCase(forms),
        GetWaitingShiftWorkUseCase(work),
        SaveVehicleFormUseCase(forms),
        TakeVehiclePhotoUseCase(forms),
        TakeLostVehiclePhotoUseCase(forms),
        CheckLocationAccessUseCase(tracking),
        GetPositionUseCase(tracking),
      ),
    )
    ..registerFactory(() => FleetEnabledCubit(WatchFleetEnabledUseCase(codes)))
    ..registerFactory(() => ShiftCodeCubit(SignInWithShiftCodeUseCase(codes)))
    ..registerFactory(
      () => ShiftCubit(
        WatchShiftUseCase(shifts),
        WatchSessionEndsUseCase(shifts),
        session,
      ),
    )
    ..registerFactory(() => FleetDriverCubit(WatchFleetDriverUseCase(shifts)))
    ..registerFactory(
      () => VehicleReturnCubit(
        StartReturnUseCase(shifts, work),
        CancelReturnUseCase(shifts, work),
      ),
    );
}
