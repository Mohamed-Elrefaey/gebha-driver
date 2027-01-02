import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/core/utils/phone_apps.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/l10n/locale_cubit.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/routes/app_navigation.dart';
import 'package:gebha_driver/core/session/fleet_session.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/theme/theme_mode_cubit.dart';
import 'package:gebha_driver/features/access/presentation/view_model/access_cubit.dart';
import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';
import 'package:gebha_driver/features/account/domain/repo/account_repo_interface.dart';
import 'package:gebha_driver/features/account/domain/use_case/remove_profile_photo_use_case.dart';
import 'package:gebha_driver/features/account/domain/use_case/set_new_orders_use_case.dart';
import 'package:gebha_driver/features/account/domain/use_case/set_profile_photo_use_case.dart';
import 'package:gebha_driver/features/account/domain/use_case/take_profile_photo_use_case.dart';
import 'package:gebha_driver/features/account/presentation/view_model/profile_photo_cubit.dart';
import 'package:gebha_driver/features/account/domain/use_case/watch_profile_use_case.dart';
import 'package:gebha_driver/features/account/presentation/view_model/account_cubit.dart';
import 'package:gebha_driver/features/app_section/view_model/app_section_cubit.dart';
import 'package:gebha_driver/features/auth/domain/entities/phone_verification.dart';
import 'package:gebha_driver/features/auth/domain/repo/auth_repo_interface.dart';
import 'package:gebha_driver/features/auth/domain/use_case/complete_profile_use_case.dart';
import 'package:gebha_driver/features/auth/domain/use_case/resend_code_use_case.dart';
import 'package:gebha_driver/features/auth/domain/use_case/reset_password_use_case.dart';
import 'package:gebha_driver/features/auth/domain/use_case/send_reset_code_use_case.dart';
import 'package:gebha_driver/features/auth/domain/use_case/sign_in_with_password_use_case.dart';
import 'package:gebha_driver/features/auth/domain/use_case/sign_out_use_case.dart';
import 'package:gebha_driver/features/auth/domain/use_case/start_login_use_case.dart';
import 'package:gebha_driver/features/auth/domain/use_case/verify_code_use_case.dart';
import 'package:gebha_driver/features/auth/presentation/view_model/complete_profile_cubit.dart';
import 'package:gebha_driver/features/auth/presentation/view_model/login_cubit.dart';
import 'package:gebha_driver/features/auth/presentation/view_model/password_cubit.dart';
import 'package:gebha_driver/features/auth/presentation/view_model/reset_password_cubit.dart';
import 'package:gebha_driver/features/auth/presentation/view_model/sign_out_cubit.dart';
import 'package:gebha_driver/features/auth/presentation/view_model/verify_phone_cubit.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/register_device_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/unregister_device_use_case.dart';
import 'package:gebha_driver/l10n/app_localizations.dart';
import 'package:gebha_driver/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_access.dart';
import 'fake_chat.dart';
import 'fake_errands.dart';
import 'fake_fleet.dart';
import 'fake_wallet.dart';
import 'fake_orders.dart';
import 'fake_saved_photos.dart';
import 'fake_support.dart';

class FakeSession implements Session {
  @override
  AccountAccess access = AccountAccess.signedOut;

  /// What the server answers. The access stays as it is when this is null.
  AccountAccess? onServer;

  /// Fails the next reads when not null.
  String? error;
  int refreshes = 0;

  @override
  FleetSession? get fleet => access == AccountAccess.fleetDriver
      ? const FleetSession(shiftId: 's1', sessionId: 'n1')
      : null;

  ResultApi<void> signOutResult = const Success(null);

  final StreamController<void> _end = StreamController.broadcast();

  @override
  String? endMessage;

  @override
  Stream<void> get ended => _end.stream;

  @override
  Future<ResultApi<AccountAccess>> refresh() async {
    refreshes++;
    if (error case final error?) return AppError(error);
    access = onServer ?? access;
    return Success(access);
  }

  /// Ends the session as the server does.
  @override
  Future<void> end(String message) async {
    endMessage = message;
    access = AccountAccess.signedOut;
    _end.add(null);
  }

  @override
  Future<ResultApi<void>> signOut() async {
    if (signOutResult is Success) {
      access = AccountAccess.signedOut;
      _end.add(null);
    }
    return signOutResult;
  }
}

/// A right code or password signs in with [signsInAs], as the server knows it.
class FakeAuthRepo implements AuthRepo {
  FakeAuthRepo(this._session);

  final FakeSession _session;

  AccountAccess signsInAs = AccountAccess.driver;
  bool registered = false;
  final List<String> codeRequests = [];
  final List<(String, String)> profiles = [];
  final List<String> newPasswords = [];

  SignedIn _signIn() {
    final isNewUser = signsInAs == AccountAccess.newUser;
    _session
      ..access = isNewUser ? AccountAccess.newUser : AccountAccess.unknown
      ..onServer = signsInAs;
    return SignedIn(isNewUser: isNewUser);
  }

  @override
  String? get phoneNumber => '+201001234567';

  @override
  Future<ResultApi<bool>> isRegistered(String phoneNumber) async =>
      Success(registered);

  @override
  Future<ResultApi<PhoneVerification>> sendCode(
    String phoneNumber, {
    int? resendToken,
  }) async {
    codeRequests.add(phoneNumber);
    return Success(CodeSent(phoneNumber: phoneNumber, verificationId: 'id'));
  }

  @override
  Future<ResultApi<PhoneVerification>> verifyCode({
    required String verificationId,
    required String smsCode,
  }) async => Success(_signIn());

  @override
  Future<ResultApi<SignedIn>> signInWithPassword({
    required String phoneNumber,
    required String password,
  }) async => password == '123456'
      ? Success(_signIn())
      : const AppError('الباسورد مش صحيح');

  @override
  Future<ResultApi<void>> completeProfile({
    required String name,
    required String password,
  }) async {
    profiles.add((name, password));
    _session
      ..access = AccountAccess.unknown
      ..onServer = AccountAccess.notDriver;
    return const Success(null);
  }

  @override
  Future<ResultApi<void>> resetPassword(String password) async {
    newPasswords.add(password);
    return const Success(null);
  }
}

class FakeAccountRepo implements AccountRepo {
  ResultApi<DriverProfile>? profile = const Success(
    DriverProfile(name: 'محمد', phone: '+201001234567'),
  );

  /// Never answers when [profile] is null.
  @override
  Stream<ResultApi<DriverProfile>> watchProfile() => switch (profile) {
    final profile? => Stream.value(profile),
    null => StreamController<ResultApi<DriverProfile>>().stream,
  };

  ResultApi<void> saveResult = const Success(null);
  final List<bool> savedNewOrders = [];

  /// What the camera or the gallery gives, or null when the driver goes back.
  ResultApi<String?> picked = const Success('me.jpg');

  /// Keeps the photo saving when not null.
  Completer<void>? photoGate;
  ResultApi<void> photoResult = const Success(null);

  /// `gallery` or `camera`, then the file that was sent, or `removed`.
  final List<String> photoActions = [];

  @override
  Future<ResultApi<String?>> takePhoto({required bool fromGallery}) async {
    photoActions.add(fromGallery ? 'gallery' : 'camera');
    return picked;
  }

  @override
  Future<ResultApi<void>> setPhoto(String filePath) => _change(filePath);

  @override
  Future<ResultApi<void>> removePhoto() => _change('removed');

  Future<ResultApi<void>> _change(String action) async {
    photoActions.add(action);
    await photoGate?.future;
    return photoResult;
  }

  @override
  Future<ResultApi<void>> setNewOrders({required bool isOn}) async {
    savedNewOrders.add(isOn);
    return saveResult;
  }
}

/// The themes and languages that every screen is laid out in at 320 px.
const List<(ThemeMode, Locale)> screenVariants = [
  (ThemeMode.light, LocaleCubit.arabic),
  (ThemeMode.dark, LocaleCubit.arabic),
  (ThemeMode.light, LocaleCubit.english),
];

class FakePhoneApps implements PhoneApps {
  final List<String> dialed = [];
  final List<GeoPosition> ways = [];
  final List<List<GeoPosition>> routes = [];
  bool canOpen = true;

  @override
  bool opensWholeRoute = true;

  @override
  Future<bool> dial(String phone) async {
    dialed.add(phone);
    return canOpen;
  }

  @override
  Future<bool> showWay(GeoPosition place) async {
    ways.add(place);
    return canOpen;
  }

  @override
  Future<bool> showRoute(List<GeoPosition> stops) async {
    routes.add(stops);
    return canOpen;
  }
}

/// The whole app on fakes.
class DriverHarness {
  DriverHarness() {
    registerOrders(orders, tracking, visitedStops, map);
    registerAccess(
      session,
      navigation,
      application: application,
      notifications: notifications,
      push: push,
    );
    registerErrands(errands);
    registerWallet(wallet);
    registerChat(orders, chat, chatOutbox);
    registerSupport(support, chatOutbox);
    registerSavedPhotos(photos);
    registerFleet(
      session,
      shiftCodes,
      shifts,
      shiftWork,
      vehicleForms,
      tracking,
      workday: fleetDay,
      tasks: fleetTasks,
    );
    serviceLocator
      ..registerSingleton<PhoneApps>(phoneApps)
      ..registerSingleton<Session>(session)
      ..registerSingleton(navigation)
      ..registerFactory(() => AccessCubit(session))
      ..registerFactory(AppSectionCubit.new)
      ..registerFactory(
        () => AccountCubit(
          WatchProfileUseCase(account),
          SetNewOrdersUseCase(account),
        ),
      )
      ..registerFactory(
        () => ProfilePhotoCubit(
          TakeProfilePhotoUseCase(account),
          SetProfilePhotoUseCase(account),
          RemoveProfilePhotoUseCase(account),
        ),
      )
      ..registerFactory(
        () => SignOutCubit(
          SignOutUseCase(
            session,
            UnregisterDeviceUseCase(push),
            RegisterDeviceUseCase(push),
          ),
        ),
      )
      ..registerFactory(() => LoginCubit(StartLoginUseCase(auth)))
      ..registerFactory(
        () => PasswordCubit(
          SignInWithPasswordUseCase(auth),
          SendResetCodeUseCase(auth),
        ),
      )
      ..registerFactory(
        () =>
            VerifyPhoneCubit(VerifyCodeUseCase(auth), ResendCodeUseCase(auth)),
      )
      ..registerFactory(() => ResetPasswordCubit(ResetPasswordUseCase(auth)))
      ..registerFactory(
        () => CompleteProfileCubit(CompleteProfileUseCase(auth)),
      );
  }

  final FakeSession session = FakeSession();
  final AppNavigation navigation = AppNavigation();
  late final FakeAuthRepo auth = FakeAuthRepo(session);
  late final FakeShiftCodeRepo shiftCodes = FakeShiftCodeRepo(session);
  final FakeShiftRepo shifts = FakeShiftRepo();
  final FakeShiftWorkRepo shiftWork = FakeShiftWorkRepo();
  final FakeVehicleFormRepo vehicleForms = FakeVehicleFormRepo();
  final fleetDay = FakeFleetWorkdayRepo();
  final fleetTasks = FakeShiftTaskRepo();
  final FakeAccountRepo account = FakeAccountRepo();
  final FakeApplicationRepo application = FakeApplicationRepo();
  final FakeNotificationsRepo notifications = FakeNotificationsRepo();
  final FakePushRepo push = FakePushRepo();
  final FakeOrdersRepo orders = FakeOrdersRepo();
  final FakeTrackingRepo tracking = FakeTrackingRepo();
  final FakeVisitedStops visitedStops = FakeVisitedStops();
  final FakeRouteMap map = FakeRouteMap();
  final FakeErrandsRepo errands = FakeErrandsRepo();
  final FakeWalletRepo wallet = FakeWalletRepo();
  final FakeChatDataSource chat = FakeChatDataSource();
  final FakeChatOutbox chatOutbox = FakeChatOutbox();
  final FakeSupportDataSource support = FakeSupportDataSource();
  final FakeOrderPhotosRepo photos = FakeOrderPhotosRepo();
  final FakePhoneApps phoneApps = FakePhoneApps();
  late ThemeModeCubit themeMode;
  late LocaleCubit locale;

  /// Opens the app as [access] and waits for the splash.
  Future<void> open(
    WidgetTester tester, {
    AccountAccess access = AccountAccess.signedOut,
    ThemeMode theme = ThemeMode.light,
    Locale language = LocaleCubit.arabic,
  }) async {
    session.access = access;
    await start(tester, theme: theme, language: language);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  }

  Future<void> start(
    WidgetTester tester, {
    ThemeMode theme = ThemeMode.light,
    Locale language = LocaleCubit.arabic,
  }) async {
    SharedPreferences.setMockInitialValues({'locale': language.languageCode});
    themeMode = await ThemeModeCubit.load(fallback: theme);
    addTearDown(themeMode.close);
    locale = await LocaleCubit.load();
    addTearDown(locale.close);
    // The texts outlive the app, and the next test may not open it.
    addTearDown(
      () => AppTexts.current = lookupAppLocalizations(LocaleCubit.fallback),
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: themeMode),
          BlocProvider.value(value: locale),
        ],
        child: const GebhaDriver(),
      ),
    );
  }
}

/// Taps [text] after scrolling to it.
Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

/// Sends the app to the background and back.
Future<void> resumeApp(WidgetTester tester) async {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
  await tester.pumpAndSettle();
}
