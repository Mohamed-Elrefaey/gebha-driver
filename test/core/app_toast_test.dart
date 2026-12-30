import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/theme/app_theme.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late BuildContext screen;

  Future<void> pumpScreen(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Builder(
          builder: (context) {
            screen = context;
            return const SizedBox.expand();
          },
        ),
      ),
    ),
  );

  testWidgets('a message shows at the top and leaves on its own', (
    tester,
  ) async {
    await pumpScreen(tester);
    AppToast.show(screen, 'أهلاً');
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(find.byType(AppToastCard)).dy, lessThan(200));

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.byType(AppToastCard), findsNothing);
  });

  testWidgets('one with a tap stays longer, and a tap closes it', (
    tester,
  ) async {
    await pumpScreen(tester);
    var taps = 0;
    AppToast.show(
      screen,
      'تفاصيل طويلة ' * 40,
      title: 'طلب جديد',
      onTap: () => taps++,
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(find.byType(AppToastCard)).dy, lessThan(200));

    await tester.tap(find.text('طلب جديد'));
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(find.byType(AppToastCard), findsNothing);
  });

  testWidgets('a new message replaces the old one', (tester) async {
    await pumpScreen(tester);
    AppToast.show(screen, 'الأولى');
    await tester.pump();
    AppToast.show(screen, 'التانية');
    await tester.pumpAndSettle();
    expect(find.text('الأولى'), findsNothing);
    expect(find.text('التانية'), findsOneWidget);

    AppToast.hide();
    await tester.pump();
    expect(find.byType(AppToastCard), findsNothing);
  });
}
