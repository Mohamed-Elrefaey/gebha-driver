import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The theme the user chose, saved on the device.
class ThemeModeCubit extends Cubit<ThemeMode> {
  ThemeModeCubit._(this._preferences, super.initialState);

  static const String _key = 'theme_mode';

  final SharedPreferences _preferences;

  /// Reads the saved choice first, so the app does not open in one theme and
  /// then switch. [fallback] is used until the user chooses.
  static Future<ThemeModeCubit> load({
    ThemeMode fallback = ThemeMode.light,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = ThemeMode.values.asNameMap()[preferences.getString(_key)];
    return ThemeModeCubit._(preferences, saved ?? fallback);
  }

  Future<void> choose(ThemeMode mode) async {
    emit(mode);
    await _preferences.setString(_key, mode.name);
  }
}
