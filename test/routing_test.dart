import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/utils/app_dialogs.dart';
import 'package:gebha_driver/features/access/presentation/view/screens/waiting_approval_screen.dart';
import 'package:gebha_driver/features/app_section/view/app_section_screen.dart';
import 'package:gebha_driver/features/auth/presentation/view/screens/complete_profile_screen.dart';
import 'package:gebha_driver/features/auth/presentation/view/screens/login_screen.dart';
import 'package:gebha_driver/features/fleet/presentation/view/screens/shift_screen.dart';
import 'package:gebha_driver/features/splash/presentation/view/screens/splash_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  late DriverHarness app;

  setUp(() => app = DriverHarness());
  tearDown(serviceLocator.reset);

  const screens = {
    AccountAccess.signedOut: LoginScreen,
    AccountAccess.newUser: CompleteProfileScreen,
    AccountAccess.notDriver: WaitingApprovalScreen,
    AccountAccess.driver: AppSectionScreen,
    AccountAccess.fleetDriver: ShiftScreen,
  };

  for (final MapEntry(key: access, value: screen) in screens.entries) {
    testWidgets('the splash opens the screen of ${access.name}', (
      tester,
    ) async {
      app.session.onServer = access;
      await app.open(
        tester,
        access: access == AccountAccess.driver ? AccountAccess.unknown : access,
      );
      expect(find.byType(screen), findsOneWidget);
      final context = tester.element(find.byType(screen));
      expect(Navigator.of(context).canPop(), isFalse);
      expect(Directionality.of(context), TextDirection.rtl);
    });

    testWidgets('${access.name} cannot open the screens of the others', (
      tester,
    ) async {
      await app.open(tester, access: access);
      final others = [
        AppRoutes.home,
        AppRoutes.waitingApproval,
        AppRoutes.completeProfile,
        AppRoutes.shift,
        '/something-new',
      ]..remove(AppRoutes.startOf(access));
      for (final route in others) {
        if (access == AccountAccess.driver && route == '/something-new') {
          continue;
        }
        app.navigation.navigatorKey.currentState!.pushNamed(route);
        await tester.pumpAndSettle();
        for (final other in screens.values) {
          expect(
            find.byType(other),
            other == screen ? findsOneWidget : findsNothing,
            reason: '$route for ${access.name}',
          );
        }
      }
    });
  }

  testWidgets('a notification waits for the loading dialog to close', (
    tester,
  ) async {
    await app.open(tester, access: AccountAccess.driver);
    final home = tester.element(find.byType(AppSectionScreen));
    AppDialogs.showLoadingDialog(home);
    await tester.pump(const Duration(seconds: 1));
    var isOpen = false;
    app.navigation.whenNotLoading().then((_) => isOpen = true);
    await tester.pump(const Duration(seconds: 1));
    expect(isOpen, isFalse);
    Navigator.of(home).pop();
    await tester.pumpAndSettle();
    expect(isOpen, isTrue);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('the splash waits for the role and offers a retry', (
    tester,
  ) async {
    app.session
      ..error = 'مفيش إنترنت'
      ..onServer = AccountAccess.driver;
    await app.open(tester, access: AccountAccess.unknown);
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('مفيش إنترنت'), findsOneWidget);

    app.session.error = null;
    await tapText(tester, 'جرّب تاني');
    expect(find.byType(AppSectionScreen), findsOneWidget);
  });

  testWidgets('checking again lets an approved driver in', (tester) async {
    await app.open(tester, access: AccountAccess.notDriver);
    await tapText(tester, 'اتأكد تاني');
    expect(find.text('الحساب لسه متوافقش عليه'), findsOneWidget);
    expect(find.byType(WaitingApprovalScreen), findsOneWidget);

    app.session.error = 'مفيش إنترنت';
    await tapText(tester, 'اتأكد تاني');
    expect(find.text('مفيش إنترنت'), findsOneWidget);

    app.session
      ..error = null
      ..onServer = AccountAccess.driver;
    await tapText(tester, 'اتأكد تاني');
    expect(find.byType(AppSectionScreen), findsOneWidget);
  });

  testWidgets('a waiting user can sign out', (tester) async {
    await app.open(tester, access: AccountAccess.notDriver);
    await tapText(tester, 'تسجيل الخروج');
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('اتسجّل خروجك'), findsNothing);
  });

  testWidgets('an ended session leaves for login and says why', (tester) async {
    await app.open(tester, access: AccountAccess.driver);
    app.session.end('الحساب ده موقوف');
    await tester.pumpAndSettle();
    expect(find.byType(AppSectionScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('الحساب ده موقوف'), findsOneWidget);
    final context = tester.element(find.byType(LoginScreen));
    expect(Navigator.of(context).canPop(), isFalse);
  });

  testWidgets('coming back to the app follows a changed role', (tester) async {
    await app.open(tester, access: AccountAccess.driver);
    await tapText(tester, 'المحفظة');
    await resumeApp(tester);
    expect(find.text('حسابك خالص'), findsOneWidget);

    app.session.onServer = AccountAccess.notDriver;
    await resumeApp(tester);
    expect(find.byType(AppSectionScreen), findsNothing);
    expect(find.byType(WaitingApprovalScreen), findsOneWidget);

    app.session.onServer = AccountAccess.driver;
    await resumeApp(tester);
    expect(find.byType(AppSectionScreen), findsOneWidget);
  });
}
