import 'package:flutter/foundation.dart';

/// Pengaturan tampilan. Tahap 5: nilainya disimpan di shared_preferences.
class SettingsProvider extends ChangeNotifier {
  bool _isGrid = true;

  bool get isGrid => _isGrid;

  void toggleGrid() {
    _isGrid = !_isGrid;
    notifyListeners();
  }
}