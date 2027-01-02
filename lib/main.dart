import 'dart:async';
import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/l10n/locale_cubit.dart';
import 'package:gebha_driver/core/routes/app_navigation.dart';
import 'package:gebha_driver/core/routes/app_router.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/networking/trial_config.dart';
import 'package:gebha_driver/core/theme/app_theme.dart';
import 'package:gebha_driver/core/theme/theme_mode_cubit.dart';
import 'package:gebha_driver/features/app_update/presentation/view_model/app_update_cubit.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/forget_shift_work_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/unregister_device_use_case.dart';
import 'package:gebha_driver/features/tracking/presentation/presence_reporter.dart';
import 'package:gebha_driver/missing_config_app.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final themeMode = await ThemeModeCubit.load();
  final locale = await LocaleCubit.load();
  try {
    await Firebase.initializeApp();
  } catch (error, stackTrace) {
    log('Firebase did not start', error: error, stackTrace: stackTrace);
    return runApp(
      MissingConfigApp(themeMode: themeMode.state, locale: locale.state),
    );
  }
  configureDependencies();
  final trial = serviceLocator<TrialConfig>();
  // Also after signing in, because its address is only for signed-in users.
  serviceLocator<FirebaseAuth>().authStateChanges().listen((user) {
    if (user != null) unawaited(trial.wake());
  });
  AppLifecycleListener(onResume: trial.wake);
  serviceLocator<PresenceReporter>().start();
  final appUpdate = serviceLocator<AppUpdateCubit>();
  AppLifecycleListener(onResume: appUpdate.check);
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: themeMode),
        BlocProvider.value(value: locale),
        BlocProvider.value(value: appUpdate),
      ],
      child: const GebhaDriver(),
    ),
  );
  // Not awaited: it is slow on a bad connection, and the app works without it.
  unawaited(appUpdate.check());
}

class GebhaDriver extends StatefulWidget {
  const GebhaDriver({super.key, this.initialRoute = AppRoutes.splash});

  final String initialRoute;

  @override
  State<GebhaDriver> createState() => _GebhaDriverState();
}

class _GebhaDriverState extends State<GebhaDriver> {
  final _session = serviceLocator<Session>();
  final _navigation = serviceLocator<AppNavigation>();
  late final StreamSubscription<void> _sessionEnd;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _sessionEnd = _session.ended.listen((_) => _onSessionEnd());
    _lifecycle = AppLifecycleListener(onResume: _onResume);
  }

  @override
  void dispose() {
    _sessionEnd.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _onSessionEnd() {
    // The user's own sign-out did this already. After the server ends the
    // session, the messages must stop too.
    if (_session.endMessage != null) {
      unawaited(serviceLocator<UnregisterDeviceUseCase>()());
      // Work of a shift is only for its own session.
      unawaited(serviceLocator<ForgetShiftWorkUseCase>()());
    }
    _navigation.openStartOf(AccountAccess.signedOut);
  }

  /// An admin may have approved, removed or disabled the driver meanwhile.
  Future<void> _onResume() async {
    final before = _session.access;
    if (before == AccountAccess.signedOut) return;
    await _session.refresh();
    final after = _session.access;
    // While the role is unknown the splash is reading it, and when the session
    // ends `ended` opens login.
    if (!mounted ||
        before == AccountAccess.unknown ||
        after == before ||
        after == AccountAccess.signedOut) {
      return;
    }
    _navigation.openStartOf(after);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: context.watch<ThemeModeCubit>().state,
      // Every route and dialog is laid out in the direction of the language.
      locale: context.watch<LocaleCubit>().state,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      navigatorKey: _navigation.navigatorKey,
      initialRoute: widget.initialRoute,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
