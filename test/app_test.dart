import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_core/theme/app_colors.dart';
import 'package:gebha_driver/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('opens right to left with the shared theme', (tester) async {
    await tester.pumpWidget(const GebhaDriver());

    final context = tester.element(find.text('تطبيق الكابتن لسه تحت التجهيز'));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(Theme.of(context).colorScheme.primary, AppColors.primary);
  });
}
