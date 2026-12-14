import 'package:flutter/foundation.dart';

import '../models/breed.dart';
import '../services/favorite_database.dart';

/// Favorit dipakai di daftar, detail, dan profil. Sekarang disimpan di
/// SQLite lewat FavoriteStore, jadi tetap ada setelah aplikasi ditutup.
class FavoriteProvider extends ChangeNotifier {
  final FavoriteStore _store;
  final List<Breed> _favorites = [];

  FavoriteProvider({required FavoriteStore store}) : _store = store;

  List<Breed> get favorites => List.unmodifiable(_favorites);
  int get count => _favorites.length;

  bool isFavorite(String id) => _favorites.any((b) => b.id == id);

  /// Dipanggil sekali saat aplikasi dibuka: baca favorit dari database.
  Future<void> load() async {
    try {
      final saved = await _store.getAll();
      _favorites
        ..clear()
        ..addAll(saved);
    } catch (_) {
      // Database gagal dibuka: aplikasi tetap jalan dengan daftar kosong.
    }
    notifyListeners();
  }

  Future<void> toggle(Breed breed) {
    return isFavorite(breed.id) ? remove(breed) : _add(breed);
  }

  Future<void> _add(Breed breed) async {
    // Tampilan diperbarui lebih dulu, database menyusul.
    _favorites.add(breed);
    notifyListeners();
    try {
      await _store.insert(breed);
    } catch (_) {
      _favorites.removeWhere((b) => b.id == breed.id); // batalkan
      notifyListeners();
    }
  }

  Future<void> remove(Breed breed) async {
    _favorites.removeWhere((b) => b.id == breed.id);
    notifyListeners();
    try {
      await _store.delete(breed.id);
    } catch (_) {
      _favorites.add(breed); // batalkan
      notifyListeners();
    }
  }
}