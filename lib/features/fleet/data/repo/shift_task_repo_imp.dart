import 'dart:async';

import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/utils/request_id.dart';
import 'package:gebha_driver/features/fleet/data/repo/fleet_errors.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';
import 'package:gebha_driver/features/fleet/domain/repo/expense_camera_interface.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_task_data_source_interface.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_task_outbox_interface.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_task_repo_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ShiftTaskRepo)
class ShiftTaskRepoImpl implements ShiftTaskRepo {
  ShiftTaskRepoImpl(
    this._session,
    this._outbox,
    this._dataSource,
    this._camera,
  );

  final Session _session;
  final ShiftTaskOutbox _outbox;
  final ShiftTaskDataSource _dataSource;
  final ExpenseCamera _camera;

  /// The try that is going on. Everyone who sends meanwhile waits for it.
  Future<ResultApi<void>>? _sending;

  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  String? get _shiftId => _session.fleet?.shiftId;

  Future<ResultApi<T>> _inShift<T>(
    Future<ResultApi<T>> Function(String shiftId) action,
  ) async => switch (_shiftId) {
    final shiftId? => await action(shiftId),
    null => AppError(texts.fleetSessionEnded, type: AppErrorType.unauthorized),
  };

  @override
  Future<ResultApi<List<ShiftTask>>> getAll() => _inShift(
    (shiftId) => guardFleet('getShiftTasks', () => _outbox.readAll(shiftId)),
  );

  @override
  Future<ResultApi<void>> add(ShiftTask task) => _inShift(
    (shiftId) => guardFleet('addShiftTask', () async {
      await _outbox.add(
        task.copyWith(requestId: newRequestId(), shiftId: shiftId),
      );
      if (task.kind == TaskKind.expense) await _outbox.clearDraft(shiftId);
      _changes.add(null);
    }, fallback: texts.errorSaveShiftWork),
  );

  @override
  Future<ResultApi<void>> send() =>
      _sending ??= _send().whenComplete(() => _sending = null);

  Future<ResultApi<void>> _send() async {
    final shiftId = _shiftId;
    if (shiftId == null) return const Success(null);
    return guardFleet('sendShiftTasks', () async {
      // Read again each time, because one may be added meanwhile.
      while (_shiftId == shiftId) {
        final task = (await _outbox.readAll(shiftId))
            .where((task) => task.refusal == null)
            .firstOrNull;
        if (task == null) return;
        await _sendOne(task);
        _changes.add(null);
      }
    });
  }

  Future<void> _sendOne(ShiftTask saved) async {
    var task = saved;
    try {
      for (final (index, photo) in saved.photos.indexed) {
        if (photo.proof != null) continue;
        final filePath = await _outbox.pathOf(task.shiftId, photo);
        if (filePath == null) {
          await _outbox.update(
            task.copyWith(refusal: TaskRefusal.photoMissing),
          );
          return;
        }
        final proof = await _dataSource.upload(
          photo,
          shiftId: task.shiftId,
          filePath: filePath,
        );
        task = task.copyWith(
          photos: [...task.photos]..[index] = photo.copyWith(proof: proof),
        );
        if (!await _outbox.update(task)) return;
        _changes.add(null);
      }
      // The session may have ended, and another shift may be open.
      if (_shiftId != task.shiftId) return;
      await _dataSource.send(task);
    } catch (error) {
      final details = callableDetails(error);
      final refusal = _refusalOf(details?['reason']);
      if (refusal == null) rethrow;
      final value = details?['above'] ?? details?['lastKm'];
      await _outbox.update(
        task.copyWith(
          refusal: refusal,
          refusalValue: value is int ? value : null,
        ),
      );
      return;
    }
    await _outbox.remove(task);
  }

  /// Null for what another try can get past.
  static TaskRefusal? _refusalOf(Object? reason) => switch (reason) {
    'approval-needed' => TaskRefusal.approvalNeeded,
    'odometer-low' => TaskRefusal.odometerLow,
    'odometer-jump' => TaskRefusal.odometerJump,
    'photo-missing' => TaskRefusal.photoMissing,
    'wrong-status' => TaskRefusal.shiftChanged,
    'invalid-input' => TaskRefusal.invalid,
    _ => null,
  };

  Future<ShiftTask?> _refused(String shiftId, String requestId) async =>
      (await _outbox.readAll(shiftId))
          .where((task) => task.requestId == requestId && task.refusal != null)
          .firstOrNull;

  @override
  Future<ResultApi<void>> remove(String requestId) => _inShift(
    (shiftId) => guardFleet('removeShiftTask', () async {
      if (await _refused(shiftId, requestId) case final task?) {
        await _outbox.remove(task);
        _changes.add(null);
      }
    }),
  );

  @override
  Future<ResultApi<void>> confirmJump(String requestId) => _inShift(
    (shiftId) => guardFleet('confirmShiftTask', () async {
      final task = await _refused(shiftId, requestId);
      if (task?.refusal != TaskRefusal.odometerJump) return;
      // Other values need another request. The new one is kept before the old
      // one goes, and they share the photos, so only the file of the old goes.
      await _outbox.add(
        task!.copyWith(
          requestId: newRequestId(),
          confirmedJump: true,
          isCorrected: true,
        ),
      );
      await _outbox.remove(task.copyWith(photos: const []));
      _changes.add(null);
    }),
  );

  @override
  Future<ResultApi<ExpenseDraft>> openDraft() => _inShift(
    (shiftId) => guardApi('openExpenseDraft', () => _outbox.readDraft(shiftId)),
  );

  /// Nothing is written for a session that ended meanwhile.
  @override
  Future<ResultApi<void>> saveDraft(ExpenseDraft draft) => _inShift(
    (shiftId) => guardApi(
      'saveExpenseDraft',
      () => _outbox.saveDraft(shiftId, draft),
      fallback: texts.errorSaveShiftWork,
    ),
  );

  @override
  Future<ResultApi<TaskPhoto?>> takePhoto(ExpensePhotoKind kind) =>
      _inShift((shiftId) async {
        final taken = await guardApi(
          'takeExpensePhoto',
          () => _camera.take(shiftId, kind),
          fallback: texts.errorCameraPermission,
        );
        return switch (taken) {
          AppError(:final messageError, :final type) => AppError(
            messageError,
            type: type,
          ),
          Success(data: null) => const Success(null),
          // The session can end while the camera is open.
          Success() when _shiftId != shiftId => const Success(null),
          Success(data: final filePath?) => await _keep(
            shiftId,
            kind,
            filePath,
            DateTime.now(),
          ),
        };
      });

  @override
  Future<ResultApi<TaskPhoto?>> takeLostPhoto() => _inShift((shiftId) async {
    final lost = await guardApi(
      'takeLostExpensePhoto',
      () => _camera.takeLost(shiftId),
    );
    return switch (lost) {
      Success(data: (final kind, final filePath, final takenAt)) => await _keep(
        shiftId,
        kind,
        filePath,
        takenAt,
      ),
      Success() => const Success(null),
      AppError(:final messageError, :final type) => AppError(
        messageError,
        type: type,
      ),
    };
  });

  Future<ResultApi<TaskPhoto?>> _keep(
    String shiftId,
    ExpensePhotoKind kind,
    String filePath,
    DateTime takenAt,
  ) => guardApi('keepExpensePhoto', () async {
    final id = newRequestId();
    return TaskPhoto(
      id: id,
      kind: kind,
      file: await _outbox.keepPhoto(shiftId, id: id, filePath: filePath),
      takenAt: takenAt,
    );
  }, fallback: texts.errorSaveShiftWork);
}
