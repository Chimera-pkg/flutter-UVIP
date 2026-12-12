import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan pilihan tema (system / light / dark) dan mem-persist-nya.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider({ThemeMode initialMode = ThemeMode.system}) : _mode = initialMode;

  static const String prefsKey = 'theme_mode';

  ThemeMode _mode;
  ThemeMode get mode => _mode;

  /// Dibaca sebelum runApp agar tidak ada flash tema.
  static Future<ThemeMode> load() async {
    final prefs = await SharedPreferences.getInstance();
    switch (prefs.getString(prefsKey)) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String _encode(ThemeMode mode) => switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };

  Future<void> setMode(ThemeMode mode) async {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefsKey, _encode(mode));
  }

  /// Toggle cepat dari homepage: pilih kebalikan dari tema efektif saat ini.
  Future<void> toggleFrom(Brightness effectiveBrightness) {
    return setMode(
      effectiveBrightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark,
    );
  }
}
