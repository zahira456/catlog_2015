import 'package:flutter/foundation.dart';

import '../models/breed.dart';

/// Daftar ras favorit yang dipakai di halaman daftar, detail, dan profil.
/// Tahap 5: penyimpanannya dipindah ke SQLite agar tidak hilang saat
/// aplikasi ditutup.
class FavoriteProvider extends ChangeNotifier {
  final List<Breed> _favorites = [];

  List<Breed> get favorites => List.unmodifiable(_favorites);
  int get count => _favorites.length;

  bool isFavorite(String id) => _favorites.any((b) => b.id == id);

  void toggle(Breed breed) {
    final index = _favorites.indexWhere((b) => b.id == breed.id);
    if (index >= 0) {
      _favorites.removeAt(index);
    } else {
      _favorites.add(breed);
    }
    notifyListeners();
  }
}
