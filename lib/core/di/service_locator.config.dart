// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:cloud_firestore/cloud_firestore.dart' as _i974;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:gebha_driver/core/di/register_module.dart' as _i752;
import 'package:gebha_driver/core/routes/app_navigation.dart' as _i478;
import 'package:gebha_driver/core/session/session.dart' as _i215;
import 'package:gebha_driver/features/access/presentation/view_model/access_cubit.dart'
    as _i794;
import 'package:gebha_driver/features/account/data/repo/account_data_source_imp.dart'
    as _i913;
import 'package:gebha_driver/features/account/data/repo/account_repo_imp.dart'
    as _i502;
import 'package:gebha_driver/features/account/domain/repo/account_data_source_interface.dart'
    as _i125;
import 'package:gebha_driver/features/account/domain/repo/account_repo_interface.dart'
    as _i971;
import 'package:gebha_driver/features/account/domain/use_case/watch_profile_use_case.dart'
    as _i123;
import 'package:gebha_driver/features/account/presentation/view_model/account_cubit.dart'
    as _i300;
import 'package:gebha_driver/features/app_section/view_model/app_section_cubit.dart'
    as _i640;
import 'package:gebha_driver/features/auth/data/repo/auth_data_source_imp.dart'
    as _i104;
import 'package:gebha_driver/features/auth/data/repo/auth_repo_imp.dart'
    as _i975;
import 'package:gebha_driver/features/auth/domain/repo/auth_data_source_interface.dart'
    as _i287;
import 'package:gebha_driver/features/auth/domain/repo/auth_repo_interface.dart'
    as _i265;
import 'package:gebha_driver/features/auth/domain/use_case/complete_profile_use_case.dart'
    as _i985;
import 'package:gebha_driver/features/auth/domain/use_case/resend_code_use_case.dart'
    as _i208;
import 'package:gebha_driver/features/auth/domain/use_case/reset_password_use_case.dart'
    as _i715;
import 'package:gebha_driver/features/auth/domain/use_case/send_reset_code_use_case.dart'
    as _i84;
import 'package:gebha_driver/features/auth/domain/use_case/sign_in_with_password_use_case.dart'
    as _i32;
import 'package:gebha_driver/features/auth/domain/use_case/sign_out_use_case.dart'
    as _i1048;
import 'package:gebha_driver/features/auth/domain/use_case/start_login_use_case.dart'
    as _i1021;
import 'package:gebha_driver/features/auth/domain/use_case/verify_code_use_case.dart'
    as _i96;
import 'package:gebha_driver/features/auth/presentation/view_model/complete_profile_cubit.dart'
    as _i446;
import 'package:gebha_driver/features/auth/presentation/view_model/login_cubit.dart'
    as _i806;
import 'package:gebha_driver/features/auth/presentation/view_model/password_cubit.dart'
    as _i410;
import 'package:gebha_driver/features/auth/presentation/view_model/reset_password_cubit.dart'
    as _i148;
import 'package:gebha_driver/features/auth/presentation/view_model/sign_out_cubit.dart'
    as _i699;
import 'package:gebha_driver/features/auth/presentation/view_model/verify_phone_cubit.dart'
    as _i711;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.factory<_i640.AppSectionCubit>(() => _i640.AppSectionCubit());
    gh.lazySingleton<_i59.FirebaseAuth>(() => registerModule.auth);
    gh.lazySingleton<_i974.FirebaseFirestore>(() => registerModule.firestore);
    gh.lazySingleton<_i478.AppNavigation>(() => _i478.AppNavigation());
    gh.lazySingleton<_i125.AccountDataSource>(
      () => _i913.FirebaseAccountDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.lazySingleton<_i971.AccountRepo>(
      () => _i502.AccountRepoImpl(gh<_i125.AccountDataSource>()),
    );
    gh.factory<_i123.WatchProfileUseCase>(
      () => _i123.WatchProfileUseCase(gh<_i971.AccountRepo>()),
    );
    gh.lazySingleton<_i287.AuthDataSource>(
      () => _i104.FirebaseAuthDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.factory<_i300.AccountCubit>(
      () => _i300.AccountCubit(gh<_i123.WatchProfileUseCase>()),
    );
    gh.lazySingleton<_i215.Session>(
      () => _i215.FirebaseSession(gh<_i59.FirebaseAuth>()),
    );
    gh.lazySingleton<_i265.AuthRepo>(
      () => _i975.AuthRepoImpl(gh<_i287.AuthDataSource>()),
    );
    gh.factory<_i794.AccessCubit>(() => _i794.AccessCubit(gh<_i215.Session>()));
    gh.factory<_i1048.SignOutUseCase>(
      () => _i1048.SignOutUseCase(gh<_i215.Session>()),
    );
    gh.factory<_i699.SignOutCubit>(
      () => _i699.SignOutCubit(gh<_i1048.SignOutUseCase>()),
    );
    gh.factory<_i985.CompleteProfileUseCase>(
      () => _i985.CompleteProfileUseCase(gh<_i265.AuthRepo>()),
    );
    gh.factory<_i208.ResendCodeUseCase>(
      () => _i208.ResendCodeUseCase(gh<_i265.AuthRepo>()),
    );
    gh.factory<_i715.ResetPasswordUseCase>(
      () => _i715.ResetPasswordUseCase(gh<_i265.AuthRepo>()),
    );
    gh.factory<_i84.SendResetCodeUseCase>(
      () => _i84.SendResetCodeUseCase(gh<_i265.AuthRepo>()),
    );
    gh.factory<_i32.SignInWithPasswordUseCase>(
      () => _i32.SignInWithPasswordUseCase(gh<_i265.AuthRepo>()),
    );
    gh.factory<_i1021.StartLoginUseCase>(
      () => _i1021.StartLoginUseCase(gh<_i265.AuthRepo>()),
    );
    gh.factory<_i96.VerifyCodeUseCase>(
      () => _i96.VerifyCodeUseCase(gh<_i265.AuthRepo>()),
    );
    gh.factory<_i711.VerifyPhoneCubit>(
      () => _i711.VerifyPhoneCubit(
        gh<_i96.VerifyCodeUseCase>(),
        gh<_i208.ResendCodeUseCase>(),
      ),
    );
    gh.factory<_i446.CompleteProfileCubit>(
      () => _i446.CompleteProfileCubit(gh<_i985.CompleteProfileUseCase>()),
    );
    gh.factory<_i148.ResetPasswordCubit>(
      () => _i148.ResetPasswordCubit(gh<_i715.ResetPasswordUseCase>()),
    );
    gh.factory<_i806.LoginCubit>(
      () => _i806.LoginCubit(gh<_i1021.StartLoginUseCase>()),
    );
    gh.factory<_i410.PasswordCubit>(
      () => _i410.PasswordCubit(
        gh<_i32.SignInWithPasswordUseCase>(),
        gh<_i84.SendResetCodeUseCase>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i752.RegisterModule {}
