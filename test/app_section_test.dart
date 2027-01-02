import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/features/account/data/model/driver_profile_dto.dart';
import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';
import 'package:gebha_driver/features/account/presentation/view/screens/account_screen.dart';
import 'package:gebha_driver/features/auth/presentation/view/screens/login_screen.dart';
import 'package:gebha_driver/main.dart' as app_main;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

void main() {
  late DriverHarness app;

  setUp(() => app = DriverHarness());
  tearDown(serviceLocator.reset);

  testWidgets('tabs keep their state, and back returns to the first', (
    tester,
  ) async {
    await app.open(tester, access: AccountAccess.driver);
    expect(find.text('مفيش طلبات دلوقتي'), findsOneWidget);
    await tapText(tester, 'الإيرند');
    expect(find.text('مفيش طلبات خدمة دلوقتي'), findsOneWidget);
    await tapText(tester, 'حسابي');
    final account = tester.element(find.byType(AccountScreen));

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('مفيش طلبات دلوقتي'), findsOneWidget);
    await tapText(tester, 'حسابي');
    expect(tester.element(find.byType(AccountScreen)), same(account));
  });

  testWidgets('the account shows the driver and changes the theme', (
    tester,
  ) async {
    await app.open(tester, access: AccountAccess.driver);
    await tester.tap(find.text('حسابي'));
    await tester.pumpAndSettle();
    expect(find.text('محمد'), findsOneWidget);
    expect(find.textContaining('0100 123 4567'), findsOneWidget);

    // The tab bar floats over the end of the screen.
    await tester.drag(find.byType(AccountScreen), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tapText(tester, 'غامق');
    final theme = Theme.of(tester.element(find.byType(AccountScreen)));
    expect(theme.scaffoldBackgroundColor, const Color(0xFF000000));
  });

  testWidgets('a driver goes offline, and an error says so', (tester) async {
    app.account.saveResult = const AppError('فشل الحفظ');
    await app.open(tester, access: AccountAccess.driver);
    await tester.tap(find.text('حسابي'));
    await tester.pumpAndSettle();
    final tile = find.descendant(
      of: find.byType(AccountScreen),
      matching: find.byType(Switch),
    );
    expect(tester.widget<Switch>(tile).value, isTrue);
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(app.account.savedNewOrders, [false]);
    expect(find.text('فشل الحفظ'), findsOneWidget);
    AppToast.hide();
    await tester.pumpAndSettle();
  });

  test('the choice is read and written beside the ones of customers', () {
    DriverProfile read(Map<String, dynamic>? data) =>
        DriverProfileDto.fromMap(data, authName: '', phone: '');
    expect(read(null).wantsNewOrders, isTrue);
    expect(
      read({
        'notificationPreferences': {'offers': false},
      }).wantsNewOrders,
      isTrue,
    );
    final saved = DriverProfileDto.newOrdersToMap(isOn: false);
    expect(saved, {
      'notificationPreferences': {'newOrders': false},
    });
    expect(read(saved).wantsNewOrders, isFalse);
  });

  testWidgets('the account loads with a skeleton and retries', (tester) async {
    app.account.profile = null;
    await app.open(tester, access: AccountAccess.driver);
    await tester.tap(find.text('حسابي'));
    await tester.pump();
    expect(find.byType(Skeleton), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    app.account.profile = const AppError('فشل');
    await app.open(tester, access: AccountAccess.driver);
    await tapText(tester, 'حسابي');
    expect(find.text('فشل'), findsOneWidget);
    app.account.profile = const Success(DriverProfile(name: 'منى', phone: ''));
    await tester.tap(find.text('جرّب تاني'));
    await tester.pumpAndSettle();
    expect(find.text('منى'), findsOneWidget);
  });

  testWidgets('a failed sign-out stays, a working one leads to login', (
    tester,
  ) async {
    await app.open(tester, access: AccountAccess.driver);
    await tapText(tester, 'حسابي');
    app.session.signOutResult = const AppError('فشل');
    // To the end of the list, where the button is clear of the tab bar.
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tapText(tester, 'تسجيل الخروج');
    expect(find.text('فشل'), findsOneWidget);
    expect(find.byType(AccountScreen), findsOneWidget);

    app.session.signOutResult = const Success(null);
    await tapText(tester, 'تسجيل الخروج');
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('a build without Firebase config says so', (tester) async {
    SharedPreferences.setMockInitialValues({});
    // Tests have no Firebase, which fails as a missing config does.
    await tester.runAsync(app_main.main);
    await tester.pumpAndSettle();
    final message = find.text('النسخة دي ناقصها إعدادات Firebase');
    expect(message, findsOneWidget);
    expect(Directionality.of(tester.element(message)), TextDirection.rtl);
  });
}
