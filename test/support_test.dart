import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/features/account/presentation/view/widget/support_entry.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  late DriverHarness app;
  String? copied;

  setUp(() {
    app = DriverHarness();
    copied = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        });
  });
  tearDown(serviceLocator.reset);

  testWidgets('the account opens the support, which copies the website', (
    tester,
  ) async {
    await app.open(tester, access: AccountAccess.driver);
    await tapText(tester, 'حسابي');
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SupportEntry));
    await tester.pumpAndSettle();
    // A build without the defines has no phone or email.
    expect(find.text('رقم الدعم'), findsNothing);
    expect(find.text('إيميل الدعم'), findsNothing);

    await tapText(tester, SupportContacts.website);
    expect(copied, SupportContacts.website);
    expect(find.text('اتنسخ'), findsOneWidget);
    AppToast.hide();
  });

  testWidgets('a given phone and email are shown', (tester) async {
    await app.open(tester, access: AccountAccess.driver);
    await tapText(tester, 'حسابي');
    await tester.pumpWidget(
      Localizations.override(
        context: tester.element(find.text('حسابي').first),
        child: const Material(
          child: SupportContacts(phone: '01000000000', email: 'a@example.com'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('01000000000'), findsOneWidget);
    expect(find.text('a@example.com'), findsOneWidget);
  });
}
