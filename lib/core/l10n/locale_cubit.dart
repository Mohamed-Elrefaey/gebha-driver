import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/l10n/place_texts.dart';
import 'package:gebha_driver/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The language the user chose, saved on the device.
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit._(this._preferences, super.initialState) {
    AppTexts.current = lookupAppLocalizations(state);
  }

  static const Locale arabic = Locale('ar');
  static const Locale english = Locale('en');

  /// Used until the user chooses, whatever the language of the phone is.
  static const Locale fallback = arabic;

  static const String _key = 'locale';

  final SharedPreferences _preferences;

  /// Reads the saved choice first, so the app does not open in one language and
  /// then switch.
  static Future<LocaleCubit> load() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_key);
    final locale = AppLocalizations.supportedLocales.firstWhere(
      (locale) => locale.languageCode == saved,
      orElse: () => fallback,
    );
    if (locale == english) await PlaceTexts.load();
    return LocaleCubit._(preferences, locale);
  }

  Future<void> choose(Locale locale) async {
    if (locale == english) await PlaceTexts.load();
    // Before the widgets are built again, because they format prices and times.
    AppTexts.current = lookupAppLocalizations(locale);
    emit(locale);
    await _preferences.setString(_key, locale.languageCode);
  }
}
