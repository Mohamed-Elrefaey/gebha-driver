import 'dart:async';

import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/utils/request_id.dart';
import 'package:gebha_driver/features/fleet/data/model/shift_work_dto.dart';
import 'package:gebha_driver/features/fleet/data/repo/fleet_errors.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_outbox_interface.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_work_data_source_interface.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_work_repo_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ShiftWorkRepo)
class ShiftWorkRepoImpl implements ShiftWorkRepo {
  ShiftWorkRepoImpl(this._session, this._outbox, this._dataSource);

  final Session _session;
  final ShiftOutbox _outbox;
  final ShiftWorkDataSource _dataSource;

  /// The try that is going on. Everyone who sends meanwhile waits for it.
  Future<ResultApi<ShiftWork?>>? _sending;

  final _changes = StreamController<ShiftWork?>.broadcast();

  @override
  Stream<ShiftWork?> get changes => _changes.stream;

  String? get _shiftId => _session.fleet?.shiftId;

  @override
  Future<ResultApi<ShiftWork>> add({
    required ShiftStage stage,
    required int odometerKm,
    required FuelLevel fuel,
    required List<ShiftPhoto> photos,
    bool confirmedJump = false,
  }) async {
    final shiftId = _shiftId;
    if (shiftId == null) return _ended();
    final result = await guardFleet('addShiftWork', () async {
      final before = await _outbox.read(shiftId);
      if (before != null && before.refusal == null) return null;
      final proofs = {
        // The server may have refused one of them. Uploading a photo again only
        // gets the first one back.
        if (before != null && before.refusal != WorkRefusal.invalid)
          for (final photo in before.photos) photo.id: photo.proof,
      };
      // Other values need another request.
      final work = ShiftWork(
        requestId: newRequestId(),
        shiftId: shiftId,
        stage: stage,
        odometerKm: odometerKm,
        fuel: fuel,
        takenAt: DateTime.now(),
        photos: [
          for (final photo in photos) photo.copyWith(proof: proofs[photo.id]),
        ],
        confirmedJump: confirmedJump,
      );
      await _outbox.add(work);
      _changes.add(work);
      return work;
    }, fallback: texts.errorSaveShiftWork);
    return _orWaiting(result);
  }

  @override
  Future<ResultApi<ShiftWork?>> getWaiting() async {
    final shiftId = _shiftId;
    if (shiftId == null) return const Success(null);
    return guardFleet('getShiftWork', () async {
      await _outbox.clear(except: shiftId);
      return _outbox.read(shiftId);
    });
  }

  @override
  Future<ResultApi<ShiftWork?>> send() =>
      _sending ??= _send().whenComplete(() => _sending = null);

  Future<ResultApi<ShiftWork?>> _send() async {
    final shiftId = _shiftId;
    if (shiftId == null) return const Success(null);
    return guardFleet('sendShiftWork', () async {
      final saved = await _outbox.read(shiftId);
      if (saved == null || saved.refusal != null) return saved;
      var work = saved;
      try {
        for (final (index, photo) in saved.photos.indexed) {
          if (photo.proof != null) continue;
          final filePath = await _outbox.pathOf(work, photo);
          if (filePath == null) {
            return await _refuse(
              work,
              WorkRefusal.photoMissing,
              missing: photo.kind,
            );
          }
          final proof = await _dataSource.upload(
            photo,
            shiftId: shiftId,
            filePath: filePath,
          );
          work = work.copyWith(
            photos: [...work.photos]..[index] = photo.copyWith(proof: proof),
          );
          if (!await _outbox.update(work)) return null;
          _changes.add(work);
        }
        // The session may have ended, and another shift may be open.
        if (_shiftId != shiftId || !await _outbox.update(work)) return null;
        await _dataSource.confirm(work);
      } catch (error) {
        final details = callableDetails(error);
        final refusal = _refusalOf(details?['reason']);
        if (refusal == null) rethrow;
        final lastKm = details?['lastKm'];
        return _refuse(
          work,
          refusal,
          lastKm: lastKm is int ? lastKm : null,
          missing: ShiftWorkDto.kindOf(details?['kind']),
        );
      }
      await _outbox.remove(work);
      _changes.add(null);
      return null;
    });
  }

  Future<ShiftWork?> _refuse(
    ShiftWork work,
    WorkRefusal refusal, {
    int? lastKm,
    ShiftPhotoKind? missing,
  }) async {
    final refused = work.refused(refusal, lastKm: lastKm, missing: missing);
    if (!await _outbox.update(refused)) return null;
    _changes.add(refused);
    return refused;
  }

  /// Null for what another try can get past, such as an order that is still open.
  static WorkRefusal? _refusalOf(Object? reason) => switch (reason) {
    'odometer-low' => WorkRefusal.odometerLow,
    'odometer-jump' => WorkRefusal.odometerJump,
    'photo-missing' => WorkRefusal.photoMissing,
    'wrong-status' => WorkRefusal.shiftChanged,
    'invalid-input' => WorkRefusal.invalid,
    _ => null,
  };

  @override
  Future<ResultApi<void>> discard(ShiftStage stage) async {
    final shiftId = _shiftId;
    if (shiftId == null) return _ended();
    final result = await guardFleet('discardShiftWork', () async {
      final work = await _outbox.read(shiftId);
      if (work?.stage == stage && work?.refusal == null) return false;
      await _outbox.removeForm(shiftId, stage);
      if (work?.stage == stage) _changes.add(null);
      return true;
    });
    return switch (result) {
      Success(data: true) => const Success(null),
      Success() => _waiting(),
      AppError(:final messageError, :final type) => AppError(
        messageError,
        type: type,
      ),
    };
  }

  @override
  Future<ResultApi<void>> forget() => guardFleet('forgetShiftWork', () async {
    await _outbox.clear();
    _changes.add(null);
  });

  /// Nothing was saved when there is no work: what is on the phone may reach the
  /// server as it is, so it must not change.
  static ResultApi<ShiftWork> _orWaiting(ResultApi<ShiftWork?> result) =>
      switch (result) {
        Success(data: final work?) => Success(work),
        Success() => _waiting(),
        AppError(:final messageError, :final type) => AppError(
          messageError,
          type: type,
        ),
      };

  static AppError<T> _waiting<T>() =>
      AppError(texts.errorShiftWorkWaiting, type: AppErrorType.badData);

  static AppError<T> _ended<T>() =>
      AppError(texts.fleetSessionEnded, type: AppErrorType.unauthorized);
}
