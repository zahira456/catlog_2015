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

  
  static const _apiKey = String.fromEnvironment('CAT_API_KEY');

  static const _timeout = Duration(seconds: 10);

  final http.Client _client;

  
  // dan tidak menyentuh jaringan asli (syarat W8).
  CatApiService({http.Client? client}) : _client = client ?? http.Client();

  Map<String, String> get _headers =>
      _apiKey.isEmpty ? const {} : {'x-api-key': _apiKey};

  Future<List<Breed>> fetchBreeds() async {
    final uri = Uri.parse('$_baseUrl/breeds');
    try {
            final response =
          await _client.get(uri, headers: _headers).timeout(_timeout);

     
      if (response.statusCode != 200) {
        throw ApiException(
            'Server membalas dengan kode ${response.statusCode}. Coba lagi nanti.');
      }

      final data = jsonDecode(response.body) as List<dynamic>;
      return data
          .map((item) => Breed.fromJson(item as Map<String, dynamic>))
          .toList();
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