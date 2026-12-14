import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._mode);

  static const _themeKey = 'theme_mode';
  ThemeMode _mode;
  bool _isSaving = false;

  ThemeMode get mode => _mode;
  bool get isSaving => _isSaving;

  static Future<ThemeMode> loadMode() async {
    try {
      final saved = await SharedPreferencesAsync().getString(_themeKey);
      return switch (saved) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    } catch (_) {
      return ThemeMode.system;
    }
  }

  Future<bool> setMode(ThemeMode mode) async {
    if (_isSaving) return false;
    if (mode == _mode) return true;

    _isSaving = true;
    notifyListeners();

    try {
      await SharedPreferencesAsync().setString(_themeKey, mode.name);
      _mode = mode;
      return true;
    } catch (_) {
      return false;
    } finally {
      _isSaving = false;
      if (hasListeners) notifyListeners();
    }
  }
}
