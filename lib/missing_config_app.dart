import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/l10n/locale_cubit.dart';
import 'package:gebha_driver/core/theme/app_theme.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/empty_state.dart';
import 'package:material_ui/material_ui.dart';

/// Runs instead of the app when the build has no Firebase config, since no
/// screen works without it.
class MissingConfigApp extends StatelessWidget {
  const MissingConfigApp({
    super.key,
    required this.themeMode,
    this.locale = LocaleCubit.fallback,
  });

  final ThemeMode themeMode;
  final Locale locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Builder(
                builder: (context) => EmptyState(
                  icon: AppIcons.tool,
                  title: context.l10n.missingConfigTitle,
                  message: context.l10n.missingConfigMessage,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
