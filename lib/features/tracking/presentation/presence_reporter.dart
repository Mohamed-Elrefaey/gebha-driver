import 'dart:async';

import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/account/domain/use_case/watch_profile_use_case.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_location.dart';
import 'package:gebha_driver/features/tracking/domain/repo/presence_data_source_interface.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/check_location_access_use_case.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/get_position_use_case.dart';
import 'package:injectable/injectable.dart';
import 'package:material_ui/material_ui.dart';

/// Tells the management, while the app is open, that it is open, and where the
/// driver is while they are online. It never asks for the location: without the
/// permission the place stays out.
@lazySingleton
class PresenceReporter {
  PresenceReporter(
    this._presence,
    this._session,
    this._watchProfile,
    this._checkAccess,
    this._getPosition,
  );

  /// The panel counts the app as open for a few minutes.
  static const Duration every = Duration(minutes: 2);

  /// The role is read soon after the app opens.
  static const Duration _untilRole = Duration(seconds: 10);

  final PresenceDataSource _presence;
  final Session _session;
  final WatchProfileUseCase _watchProfile;
  final CheckLocationAccessUseCase _checkAccess;
  final GetPositionUseCase _getPosition;

  AppLifecycleListener? _lifecycle;
  StreamSubscription<void>? _users;
  StreamSubscription<void>? _profile;
  Timer? _timer;

  String? _userId;
  bool _isOnline = false;
  bool _isOpen = true;

  /// Grows with every change, so that a slow position is not written after it.
  int _run = 0;

  /// Called once, when the app starts.
  void start() {
    _lifecycle = AppLifecycleListener(onResume: _open, onPause: _close);
    _users = _presence.users.listen(_onUser);
  }

  void _onUser(String? userId) {
    if (userId == _userId) return;
    unawaited(_profile?.cancel());
    _profile = null;
    _isOnline = false;
    _userId = userId;
    if (userId == null) {
      // The rules let nobody delete it now. The panel drops it as it gets old.
      _stop();
      return;
    }
    _profile = _watchProfile().listen((result) {
      final isOnline = switch (result) {
        Success(:final data) => data.wantsNewOrders,
        AppError() => false,
      };
      if (isOnline == _isOnline) return;
      _isOnline = isOnline;
      unawaited(_tell());
    });
    unawaited(_tell());
  }

  void _open() {
    _isOpen = true;
    unawaited(_tell());
  }

  void _close() {
    _isOpen = false;
    _stop();
    if (_userId case final userId?) _presence.leave(userId).ignore();
  }

  void _stop() {
    _run++;
    _timer?.cancel();
  }

  Future<void> _tell() async {
    _stop();
    final userId = _userId;
    if (userId == null || !_isOpen) return;
    if (_session.access == AccountAccess.unknown) {
      _timer = Timer(_untilRole, _tell);
      return;
    }
    final run = _run;
    final place = await _place();
    if (run != _run) return;
    // Nothing in the app needs it, so a failure is not shown.
    _presence.tell(userId, place).ignore();
    _timer = Timer(every, _tell);
  }

  Future<GeoPosition?> _place() async {
    // One of Gebha's own drivers has no switch: their shift is what puts them on,
    // and the server gives an order to the nearest of them.
    final isOn = switch (_session.access) {
      AccountAccess.fleetDriver => true,
      AccountAccess.driver => _isOnline,
      _ => false,
    };
    if (!isOn) return null;
    if (await _checkAccess() != LocationAccess.granted) return null;
    return switch (await _getPosition()) {
      Success(:final data) => data.place,
      AppError() => null,
    };
  }

  @disposeMethod
  void dispose() {
    _stop();
    _lifecycle?.dispose();
    unawaited(_users?.cancel());
    unawaited(_profile?.cancel());
  }
}
