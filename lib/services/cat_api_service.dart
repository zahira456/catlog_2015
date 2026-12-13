import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/breed.dart';

/// Error dengan pesan yang bisa langsung ditampilkan ke pengguna.
class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

/// Semua kode HTTP ada di sini, terpisah dari widget (syarat W4).
class CatApiService {
  static const _baseUrl = 'https://api.thecatapi.com/v1';

  // Isi lewat: flutter run --dart-define=CAT_API_KEY=xxxx
  // Jangan tulis key langsung di kode / jangan di-commit.
  static const _apiKey = String.fromEnvironment('CAT_API_KEY');

  static const _timeout = Duration(seconds: 10);

  final http.Client _client;

  // Client bisa diganti dari luar, sehingga test memakai MockClient
  // dan tidak menyentuh jaringan asli (syarat W8).
  CatApiService({http.Client? client}) : _client = client ?? http.Client();

  Map<String, String> get _headers =>
      _apiKey.isEmpty ? const {} : {'x-api-key': _apiKey};

  /// GET /breeds -> daftar ras.
  Future<List<Breed>> fetchBreeds() async {
    final data = await _getList('/breeds');
    return data
        .map((item) => Breed.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// GET /images/search?breed_ids=... -> URL foto untuk galeri satu ras.
  Future<List<String>> fetchBreedImages(String breedId, {int limit = 8}) async {
    final data =
        await _getList('/images/search?breed_ids=$breedId&limit=$limit');
    return data
        .map((item) => (item as Map<String, dynamic>)['url'])
        .whereType<String>()
        .toList();
  }

  /// Satu tempat untuk: timeout, cek statusCode, dan terjemahan error.
  Future<List<dynamic>> _getList(String path) async {
    final uri = Uri.parse('$_baseUrl$path');
    try {
      final response =
          await _client.get(uri, headers: _headers).timeout(_timeout);

      if (response.statusCode == 401 || response.statusCode == 403) {
        throw ApiException('Akses ditolak. API key tidak ada atau tidak valid.');
      }
      if (response.statusCode != 200) {
        throw ApiException(
            'Server membalas dengan kode ${response.statusCode}. Coba lagi nanti.');
      }

      return jsonDecode(response.body) as List<dynamic>;
    } on TimeoutException {
      throw ApiException('Koneksi terlalu lama. Periksa internet kamu.');
    } on SocketException {
      throw ApiException('Tidak ada koneksi internet.');
    } on http.ClientException {
      throw ApiException('Gagal terhubung ke server.');
    } on FormatException {
      throw ApiException('Format data dari server tidak dikenali.');
    }
  }
}