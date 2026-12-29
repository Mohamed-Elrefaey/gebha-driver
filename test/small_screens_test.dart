import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';
import 'package:gebha_driver/features/auth/domain/entities/phone_verification.dart';
import 'package:gebha_driver/missing_config_app.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

/// Opens every screen at 320 px in both themes. A widget that does not fit
/// throws, which fails the test.
void main() {
  late DriverHarness app;

  setUp(() => app = DriverHarness());
  tearDown(serviceLocator.reset);

  for (final (theme, language) in screenVariants) {
    testWidgets(
      'every screen fits and can be tapped, ${theme.name} $language',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        app.account.profile = const Success(
          DriverProfile(
            name: 'عبد الرحمن محمد عبد العزيز إبراهيم عبد الرحمن',
            phone: '+201001234567',
          ),
        );

        Future<void> check(String screen) async {
          expect(tester.takeException(), isNull, reason: screen);
          await expectLater(
            tester,
            meetsGuideline(iOSTapTargetGuideline),
            reason: screen,
          );
        }

        app.session.endMessage = 'جلستك انتهت، سجّل دخولك تاني';
        await app.open(tester, theme: theme, language: language);
        await check('login');

        Future<void> visit(String route, [Object? arguments]) async {
          final navigator = app.navigation.navigatorKey.currentState!;
          navigator.pushNamed(route, arguments: arguments);
          await tester.pumpAndSettle();
          await check(route);
        }

        const sent = CodeSent(
          phoneNumber: '+201001234567',
          verificationId: 'i',
        );
        await visit(
          AppRoutes.password,
          const PasswordRequired('+201001234567'),
        );
        await visit(AppRoutes.verifyPhone, sent);
        await visit(AppRoutes.terms);
        app.session.access = AccountAccess.newUser;
        await visit(AppRoutes.completeProfile);
        await visit(AppRoutes.resetPassword);
        app.session.access = AccountAccess.notDriver;
        await visit(AppRoutes.waitingApproval);
        app.session.error = 'مفيش اتصال بالإنترنت، اتأكد وجرّب تاني';
        await visit(AppRoutes.opening);
        app.session.access = AccountAccess.driver;
        await visit(AppRoutes.home);
        for (final tab in [
          texts.tabErrands,
          texts.tabWallet,
          texts.tabAccount,
        ]) {
          await tapText(tester, tab);
          await check(tab);
        }

        await tester.pumpWidget(
          MissingConfigApp(themeMode: theme, locale: language),
        );
        await tester.pumpAndSettle();
        await check('missing config');
      },
    );
  }
}
