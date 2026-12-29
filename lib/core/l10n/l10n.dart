import 'package:flutter/widgets.dart';
import 'package:gebha_driver/l10n/app_localizations.dart';

export 'package:gebha_driver/l10n/app_localizations.dart';

extension L10n on BuildContext {
  /// The texts in the language of the app. A widget that reads them is built
  /// again when the language changes.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
