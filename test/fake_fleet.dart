import 'dart:async';

import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_code_repo_interface.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/sign_in_with_shift_code_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/watch_fleet_enabled_use_case.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/fleet_enabled_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_code_cubit.dart';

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

void registerFleet(FakeShiftCodeRepo codes) {
  serviceLocator
    ..registerFactory(() => FleetEnabledCubit(WatchFleetEnabledUseCase(codes)))
    ..registerFactory(() => ShiftCodeCubit(SignInWithShiftCodeUseCase(codes)));
}
