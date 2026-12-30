import 'dart:async';
import 'dart:developer';

import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/notifications/domain/entities/notification_target.dart';
import 'package:gebha_driver/features/notifications/domain/entities/push_message.dart';
import 'package:gebha_driver/features/notifications/domain/repo/push_data_source_interface.dart';
import 'package:gebha_driver/features/notifications/domain/repo/push_repo_interface.dart';

@LazySingleton(as: PushRepo)
class PushRepoImpl implements PushRepo {
  PushRepoImpl(this._remoteDataSource);

  final PushDataSource _remoteDataSource;

  /// Short, because the user waits for it while signing out.
  static const Duration _signOutTimeout = Duration(seconds: 5);

  StreamSubscription<void>? _tokenChanges;
  String? _token;

  @override
  Future<ResultApi<void>> registerDevice() => _run('registerDevice', () async {
    await _tokenChanges?.cancel();
    final changes = _tokenChanges = _remoteDataSource.tokenChanges.listen(
      (token) => unawaited(
        _run('saveDevice', () => _save(token), timeout: serverTimeout),
      ),
    );
    final token = await _remoteDataSource.getToken();
    // The user may have signed out meanwhile.
    if (token != null && changes == _tokenChanges) await _save(token);
  });

  Future<void> _save(String token) {
    _token = token;
    return _remoteDataSource.saveDevice(token);
  }

  /// Tries both steps, because either one is enough to stop the messages.
  @override
  Future<ResultApi<void>> unregisterDevice() async {
    // First, so that a new token is not saved for a user who is leaving.
    final changes = _tokenChanges;
    _tokenChanges = null;
    unawaited(changes?.cancel());

    final token = _token;
    _token = null;
    final results = await Future.wait([
      if (token != null)
        _run(
          'deleteDevice',
          () => _remoteDataSource.deleteDevice(token),
          timeout: _signOutTimeout,
        ),
      _run(
        'deleteToken',
        _remoteDataSource.deleteToken,
        timeout: _signOutTimeout,
      ),
    ]);
    return results.firstWhere(
      (result) => result is Success,
      orElse: () => results.last,
    );
  }

  @override
  Future<ResultApi<bool>> isAllowed() =>
      _run('isAllowed', _remoteDataSource.isAllowed);

  @override
  Future<ResultApi<bool>> requestPermission() =>
      _run('requestPermission', _requestPermission);

  @override
  Future<ResultApi<bool>> requestPermissionOnce() =>
      _run('requestPermissionOnce', () async {
        return await _remoteDataSource.wasPermissionAsked()
            ? _remoteDataSource.isAllowed()
            : _requestPermission();
      });

  Future<bool> _requestPermission() async {
    final isAllowed = await _remoteDataSource.requestPermission();
    await _remoteDataSource.markPermissionAsked();
    return isAllowed;
  }

  @override
  Stream<NotificationTarget> watchOpened() => Stream.multi((controller) {
    // Listens before it asks for the first one, so no tap is missed.
    final subscription = _remoteDataSource.openedTargets.listen(
      controller.add,
      onError: (Object error, StackTrace stackTrace) =>
          log('openedTargets failed', error: error, stackTrace: stackTrace),
    );
    controller.onCancel = subscription.cancel;
    unawaited(
      _run('takeLaunchTarget', () async {
        final target = await _remoteDataSource.takeLaunchTarget();
        if (target != null) controller.add(target);
      }),
    );
  });

  @override
  Stream<PushMessage> watchReceived() {
    unawaited(_run('playSoundWhileOpen', _remoteDataSource.playSoundWhileOpen));
    return _remoteDataSource.receivedMessages.handleError(
      (Object error, StackTrace stackTrace) =>
          log('receivedMessages failed', error: error, stackTrace: stackTrace),
    );
  }

  Future<ResultApi<T>> _run<T>(
    String operation,
    Future<T> Function() action, {
    Duration? timeout,
  }) => guardApi(
    operation,
    action,
    fallback: texts.errorSetUpNotifications,
    timeout: timeout,
  );
}
