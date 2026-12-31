import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_location.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_position.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/check_location_access_use_case.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/get_position_use_case.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/request_location_access_use_case.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/share_position_use_case.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/watch_position_use_case.dart';
import 'package:injectable/injectable.dart';

/// Where the driver is, for sorting the available orders, and for the customers
/// of the open ones. The state is null until [load] is called.
///
/// One for the whole app, because the order screens show it too.
@lazySingleton
class LocationCubit extends Cubit<BaseState<DriverLocation>?> {
  LocationCubit(
    this._checkAccess,
    this._requestAccess,
    this._getPosition,
    this._watchPosition,
    this._sharePosition,
  ) : super(null);

  /// The customers see a new position after either of these.
  static const Duration shareEvery = Duration(seconds: 15);
  static const double shareAfterMeters = 50;

  /// Smaller moves do not sort the list again under the driver's finger.
  static const double _visibleMoveMeters = 500;

  final CheckLocationAccessUseCase _checkAccess;
  final RequestLocationAccessUseCase _requestAccess;
  final GetPositionUseCase _getPosition;
  final WatchPositionUseCase _watchPosition;
  final SharePositionUseCase _sharePosition;

  /// The newest place, for the map. The state changes only after a longer move.
  ValueListenable<GeoPosition?> get here => _here;
  final ValueNotifier<GeoPosition?> _here = ValueNotifier(null);

  StreamSubscription<void>? _positions;
  LocationAccess? _access;
  GeoPosition? _place;
  Set<String> _orderIds = const {};

  /// Null when the customers of the open orders have not seen any yet.
  DriverPosition? _lastShared;
  bool _isSharing = false;

  /// Reads the position if the driver allowed it before. Never asks.
  Future<void> load() async => _use(await _checkAccess());

  /// Asks the driver, after a card has explained why.
  Future<void> allow() async => _use(await _requestAccess());

  /// Shares the position with these orders only, and stops when there are none.
  void follow(Set<String> orderIds) {
    if (setEquals(orderIds, _orderIds)) return;
    _orderIds = orderIds;
    _lastShared = null;
    _listen();
  }

  Future<void> _use(LocationAccess access) async {
    if (isClosed) return;
    _access = access;
    _show();
    _listen();
    if (access != LocationAccess.granted || _positions != null) return;
    final result = await _getPosition();
    if (isClosed) return;
    if (result case Success(data: final position)) {
      _place = _here.value = position.place;
      _show();
    }
  }

  void _show() {
    if (_access case final access?) {
      emit(SuccessState(DriverLocation(access: access, place: _place)));
    }
  }

  void _listen() {
    if (_access != LocationAccess.granted || _orderIds.isEmpty) {
      _stop();
      return;
    }
    _positions ??= _watchPosition().listen((result) {
      switch (result) {
        case Success(:final data):
          _onPosition(data);
        case AppError():
          unawaited(_onLost());
      }
    });
  }

  void _stop() {
    unawaited(_positions?.cancel());
    _positions = null;
  }

  /// The driver may have turned the location off. It starts again on [load].
  Future<void> _onLost() async {
    _stop();
    final access = await _checkAccess();
    if (isClosed) return;
    _access = access;
    _show();
  }

  void _onPosition(DriverPosition position) {
    _here.value = position.place;
    final shown = _place;
    if (shown == null || shown.metersTo(position.place) >= _visibleMoveMeters) {
      _place = position.place;
      _show();
    }
    unawaited(_share(position));
  }

  Future<void> _share(DriverPosition position) async {
    if (_isSharing || !_isDue(position)) return;
    final orderIds = _orderIds;
    _isSharing = true;
    final result = await _sharePosition(orderIds, position);
    _isSharing = false;
    // After a failure the next position is tried at once.
    if (result is Success && identical(orderIds, _orderIds)) {
      _lastShared = position;
    }
  }

  bool _isDue(DriverPosition position) {
    final last = _lastShared;
    return last == null ||
        position.at.difference(last.at) >= shareEvery ||
        position.place.metersTo(last.place) >= shareAfterMeters;
  }

  @override
  Future<void> close() {
    _stop();
    _here.dispose();
    return super.close();
  }
}
