import 'package:flutter/foundation.dart';

import '../models/breed.dart';
import '../services/cat_api_service.dart';

enum LoadStatus { loading, success, error }

/// Menyimpan data ras dari API, status pemuatan, dan filter asal negara.
class BreedProvider extends ChangeNotifier {
  final CatApiService _service;

  BreedProvider({CatApiService? service})
      : _service = service ?? CatApiService();

  LoadStatus _status = LoadStatus.loading;
  List<Breed> _breeds = [];
  String _errorMessage = '';
  String? _selectedOrigin; // null = semua negara

  LoadStatus get status => _status;
  String get errorMessage => _errorMessage;
  String? get selectedOrigin => _selectedOrigin;

  List<String> get origins {
    final set = _breeds.map((b) => b.origin).where((o) => o != '-').toSet();
    final list = set.toList()..sort();
    return list;
  }

  List<Breed> get filteredBreeds {
    final origin = _selectedOrigin;
    if (origin == null) return List.unmodifiable(_breeds);
    return _breeds.where((b) => b.origin == origin).toList();
  }

  Future<void> loadBreeds() async {
    if (_status != LoadStatus.loading) {
      _status = LoadStatus.loading;
      notifyListeners();
    }

    try {
      _breeds = await _service.fetchBreeds();
      _selectedOrigin = null;
      _status = LoadStatus.success;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = LoadStatus.error;
    } catch (_) {
      _errorMessage = 'Terjadi kesalahan tak terduga.';
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  void setOrigin(String? origin) {
    _selectedOrigin = origin;
    notifyListeners();
  }

  /// Foto galeri satu ras.
  Future<List<String>> loadGallery(String breedId) =>
      _service.fetchBreedImages(breedId);
}