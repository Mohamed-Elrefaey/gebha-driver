import 'package:gebha_driver/core/theme/app_theme.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/empty_state.dart';
import 'package:material_ui/material_ui.dart';

/// Runs instead of the app when the build has no Firebase config, since no
/// screen works without it.
class MissingConfigApp extends StatelessWidget {
  const MissingConfigApp({super.key, required this.themeMode});

  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'جبها كابتن',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: EmptyState(
                icon: AppIcons.tool,
                title: 'النسخة دي ناقصها إعدادات Firebase',
                message:
                    'مش هينفع تسجّل دخولك منها. نزّل نسخة تانية أو كلّم اللي '
                    'بعتهالك.',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
