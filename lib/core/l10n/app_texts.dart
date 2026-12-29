import 'package:gebha_driver/core/l10n/locale_cubit.dart';
import 'package:gebha_driver/l10n/app_localizations.dart';

/// The texts for code that has no `BuildContext`: repos, cubits, validators and
/// formatters. Widgets read `context.l10n` instead.
///
/// It is not in the service locator, because `MissingConfigApp` and the static
/// validators work without it. Only [LocaleCubit] changes it.
abstract final class AppTexts {
  static AppLocalizations current = lookupAppLocalizations(
    LocaleCubit.fallback,
  );
}

AppLocalizations get texts => AppTexts.current;
