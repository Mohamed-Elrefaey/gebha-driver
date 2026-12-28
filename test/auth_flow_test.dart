import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/features/access/presentation/view/screens/waiting_approval_screen.dart';
import 'package:gebha_driver/features/app_section/view/app_section_screen.dart';
import 'package:gebha_driver/features/auth/presentation/view/screens/complete_profile_screen.dart';
import 'package:gebha_driver/features/auth/presentation/view/screens/password_screen.dart';
import 'package:gebha_driver/features/auth/presentation/view/screens/reset_password_screen.dart';
import 'package:gebha_driver/features/auth/presentation/view/screens/verify_phone_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  late DriverHarness app;

  setUp(() => app = DriverHarness());
  tearDown(serviceLocator.reset);

  Future<void> submitPhone(WidgetTester tester) async {
    await app.open(tester);
    await tester.enterText(find.byType(TextField), '01001234567');
    await tapText(tester, 'كمّل');
  }

  testWidgets('a registered number signs in by password, without an SMS', (
    tester,
  ) async {
    app.auth.registered = true;
    await submitPhone(tester);
    expect(find.byType(PasswordScreen), findsOneWidget);
    expect(app.auth.codeRequests, isEmpty);

    await tester.enterText(find.byType(TextField), '000000');
    await tester.pumpAndSettle();
    expect(find.text('الباسورد مش صحيح'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(AppSectionScreen));
    expect(Navigator.of(context).canPop(), isFalse);
  });

  testWidgets('a customer who signs in waits for approval', (tester) async {
    app.auth
      ..registered = true
      ..signsInAs = AccountAccess.notDriver;
    await submitPhone(tester);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();
    expect(find.byType(WaitingApprovalScreen), findsOneWidget);
  });

  testWidgets('a new number needs a code, a profile and the terms', (
    tester,
  ) async {
    app.auth.signsInAs = AccountAccess.newUser;
    await submitPhone(tester);
    expect(find.byType(VerifyPhoneScreen), findsOneWidget);
    expect(app.auth.codeRequests, ['+201001234567']);

    await tester.enterText(find.byType(TextField), '914870');
    await tester.pumpAndSettle();
    expect(find.byType(CompleteProfileScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, ' محمد ');
    await tester.enterText(find.byType(TextField).last, '123456');
    await tester.pump();
    await tapText(tester, 'إنشاء الحساب');
    expect(app.auth.profiles, isEmpty, reason: 'the terms are not accepted');

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tapText(tester, 'موافق وكمّل');
    await tapText(tester, 'إنشاء الحساب');
    expect(app.auth.profiles, [('محمد', '123456')]);
    expect(find.byType(WaitingApprovalScreen), findsOneWidget);
  });

  testWidgets('a forgotten password is replaced after an SMS code', (
    tester,
  ) async {
    app.auth.registered = true;
    await submitPhone(tester);
    await tapText(tester, 'نسيت الباسورد؟');
    expect(find.byType(VerifyPhoneScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField), '914870');
    await tester.pumpAndSettle();
    expect(find.byType(ResetPasswordScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField), '654321');
    await tester.pump();
    await tapText(tester, 'احفظ وادخل');
    expect(app.auth.newPasswords, ['654321']);
    expect(find.byType(AppSectionScreen), findsOneWidget);
  });
}
