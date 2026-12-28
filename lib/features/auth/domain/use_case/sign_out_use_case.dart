import 'dart:async';

import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/register_device_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/unregister_device_use_case.dart';
import 'package:injectable/injectable.dart';

@injectable
class SignOutUseCase {
  const SignOutUseCase(
    this._session,
    this._unregisterDevice,
    this._registerDevice,
  );

  final Session _session;
  final UnregisterDeviceUseCase _unregisterDevice;
  final RegisterDeviceUseCase _registerDevice;

  /// Stops push messages first, because that needs the signed-in user. Its
  /// result is ignored, so the user can always sign out.
  Future<ResultApi<void>> call() async {
    await _unregisterDevice();
    final result = await _session.signOut();
    // Still signed in, so the messages go on.
    if (result is AppError) unawaited(_registerDevice());
    return result;
  }
}
