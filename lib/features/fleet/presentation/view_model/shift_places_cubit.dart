import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/record_place_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/report_place_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/send_track_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/sync_places_use_case.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_position.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/get_position_use_case.dart';
import 'package:injectable/injectable.dart';

/// Records where the vehicle is while the driver has it, tells the server, and
/// sends the track of each hour. Only while the app is open: the app has no
/// permission to read the place in the background. The state is the time between
/// points as the server said it, and null until then.
@injectable
class ShiftPlacesCubit extends Cubit<Duration?> {
  ShiftPlacesCubit(
    this._sync,
    this._getPosition,
    this._record,
    this._report,
    this._sendTrack,
  ) : super(null);

  /// Until the server says how long to wait, and after the vehicle is back.
  static const Duration retryEvery = Duration(seconds: 30);

  final SyncPlacesUseCase _sync;
  final GetPositionUseCase _getPosition;
  final RecordPlaceUseCase _record;
  final ReportPlaceUseCase _report;
  final SendTrackUseCase _sendTrack;

  Timer? _timer;
  ShiftStatus? _status;
  bool _isOpen = true;
  bool _isSynced = false;
  bool _isTicking = false;

  /// The hour that is going on is to be sent too, as the return has started.
  bool _sendsCurrent = false;

  bool get _isRecording =>
      _status == ShiftStatus.active || _status == ShiftStatus.returning;

  bool get _isFollowing => _isRecording || _status == ShiftStatus.settling;

  void follow(ShiftStatus? status) {
    if (status == _status) return;
    _status = status;
    if (status == ShiftStatus.returning) _sendsCurrent = true;
    unawaited(_tick());
  }

  /// The driver left the app, or came back to it.
  void setOpen(bool isOpen) {
    _isOpen = isOpen;
    if (!isOpen) return _timer?.cancel();
    // The clock of the phone may have changed meanwhile.
    _isSynced = false;
    unawaited(_tick());
  }

  /// The rest of the hour, such as before the return is confirmed.
  Future<void> flush() {
    _sendsCurrent = true;
    return _tick();
  }

  Future<void> _tick() async {
    if (_isTicking || !_isOpen || !_isFollowing || isClosed) return;
    _isTicking = true;
    _timer?.cancel();
    if (!_isSynced) await _syncOnce();
    if (_isRecording && !isClosed) await _point();
    if (!isClosed) await _send();
    _isTicking = false;
    _schedule();
  }

  Future<void> _syncOnce() async {
    if (await _sync() case Success(:final data)) {
      _isSynced = true;
      if (data != null && !isClosed) emit(data);
    }
  }

  Future<void> _point() async {
    final position = await _getPosition();
    if (position is! Success<DriverPosition> || isClosed || !_isRecording) {
      return;
    }
    final recorded = await _record(position.data);
    if (recorded case Success(data: final point?)) {
      // Not waited for: a slow network must not slow the recording down. One that
      // fails is not sent again, as the next one is newer.
      unawaited(
        _report(point).then((answer) {
          if (isClosed) return;
          if (answer case Success(data: final interval?)
              when interval != state) {
            emit(interval);
            _schedule();
          }
        }),
      );
    }
  }

  Future<void> _send() async {
    final isRecording = _isRecording;
    final sent = await _sendTrack(
      isRecording: isRecording,
      withCurrent: _sendsCurrent || !isRecording,
    );
    if (sent is Success) _sendsCurrent = false;
  }

  void _schedule() {
    _timer?.cancel();
    if (_isTicking || !_isOpen || !_isFollowing || isClosed) return;
    _timer = Timer(_isRecording ? state ?? retryEvery : retryEvery, _tick);
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
