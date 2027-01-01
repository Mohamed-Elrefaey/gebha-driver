import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/utils/request_id.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_form.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_outbox_interface.dart';
import 'package:gebha_driver/features/fleet/domain/repo/vehicle_form_repo_interface.dart';
import 'package:gebha_driver/features/fleet/domain/repo/vehicle_photo_data_source_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: VehicleFormRepo)
class VehicleFormRepoImpl implements VehicleFormRepo {
  const VehicleFormRepoImpl(this._session, this._outbox, this._photos);

  final Session _session;
  final ShiftOutbox _outbox;
  final VehiclePhotoDataSource _photos;

  @override
  Future<ResultApi<VehicleForm>> open(ShiftStage stage) => _inShift(
    (shiftId) =>
        guardApi('openVehicleForm', () => _outbox.readForm(shiftId, stage)),
  );

  /// Nothing is written for a session that ended meanwhile.
  @override
  Future<ResultApi<void>> save(VehicleForm form) => _inShift(
    (shiftId) => guardApi('saveVehicleForm', () async {
      if (form.shiftId == shiftId) await _outbox.saveForm(form);
    }, fallback: texts.errorSaveShiftWork),
  );

  @override
  Future<ResultApi<ShiftPhoto?>> takePhoto(
    ShiftStage stage,
    ShiftPhotoKind kind,
  ) => _inShift((shiftId) async {
    final taken = await guardApi(
      'takeShiftPhoto',
      () => _photos.take(shiftId, stage, kind),
      fallback: texts.errorCameraPermission,
    );
    return switch (taken) {
      AppError(:final messageError, :final type) => AppError(
        messageError,
        type: type,
      ),
      Success(data: null) => const Success(null),
      // The session can end while the camera is open.
      Success() when _session.fleet?.shiftId != shiftId => const Success(null),
      Success(data: final filePath?) => await _keep(
        shiftId,
        kind,
        filePath,
        DateTime.now(),
      ),
    };
  });

  @override
  Future<ResultApi<ShiftPhoto?>> takeLostPhoto(ShiftStage stage) =>
      _inShift((shiftId) async {
        final lost = await guardApi(
          'takeLostShiftPhoto',
          () => _photos.takeLost(shiftId, stage),
        );
        return switch (lost) {
          Success(data: (final kind, final filePath, final takenAt)) =>
            await _keep(shiftId, kind, filePath, takenAt),
          Success() => const Success(null),
          AppError(:final messageError, :final type) => AppError(
            messageError,
            type: type,
          ),
        };
      });

  Future<ResultApi<ShiftPhoto?>> _keep(
    String shiftId,
    ShiftPhotoKind kind,
    String filePath,
    DateTime takenAt,
  ) => guardApi('keepShiftPhoto', () async {
    final id = newRequestId();
    return ShiftPhoto(
      id: id,
      kind: kind,
      file: await _outbox.keepPhoto(shiftId, id: id, filePath: filePath),
      takenAt: takenAt,
    );
  }, fallback: texts.errorSaveShiftWork);

  Future<ResultApi<T>> _inShift<T>(
    Future<ResultApi<T>> Function(String shiftId) action,
  ) async => switch (_session.fleet?.shiftId) {
    final shiftId? => await action(shiftId),
    null => AppError(texts.fleetSessionEnded, type: AppErrorType.unauthorized),
  };
}
