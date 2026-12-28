import 'package:gebha_core/theme/app_text_styles.dart';
import 'package:gebha_core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const GebhaDriver());

class GebhaDriver extends StatelessWidget {
  const GebhaDriver({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'جبها كابتن',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // The app is Arabic only, so every route and dialog is laid out RTL.
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const Scaffold(
        body: Center(
          child: Text(
            'تطبيق الكابتن لسه تحت التجهيز',
            style: AppTextStyles.heading,
          ),
        ),
      ),
    );
  }
}
