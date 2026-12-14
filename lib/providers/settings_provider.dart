import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pengaturan tampilan yang disimpan di shared_preferences (W5).
/// Key: 'is_grid' (bool), 'dark_mode' (bool).
class SettingsProvider extends ChangeNotifier {
  static const _gridKey = 'is_grid';
  static const _darkKey = 'dark_mode';

  final SharedPreferences _prefs;
  bool _isGrid;
  bool _isDark;

  SettingsProvider(this._prefs)
      : _isGrid = _prefs.getBool(_gridKey) ?? true,
        _isDark = _prefs.getBool(_darkKey) ?? false;

  bool get isGrid => _isGrid;
  bool get isDark => _isDark;

  Future<void> toggleGrid() async {
    _isGrid = !_isGrid;
    notifyListeners();
    await _prefs.setBool(_gridKey, _isGrid);
  }

  Future<void> toggleDark() async {
    _isDark = !_isDark;
    notifyListeners();
    await _prefs.setBool(_darkKey, _isDark);
  }
}