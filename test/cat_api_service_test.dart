import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';


import 'package:catlog_2015/models/breed.dart';
import 'package:catlog_2015/services/cat_api_service.dart';

void main() {
    final sampleJson = {
    'id': 'abys',
    'name': 'Abyssinian',
    'origin': 'Egypt',
    'temperament': 'Active, Energetic',
    'description': 'Kucing aktif.',
    'history': 'Ras tua.',
    'breed_group': 'Short-haired',
    'alt_names': 'Aby',
    'life_span': '14-17',
    'weight': {'imperial': '8-12', 'metric': '3.6-5.4'},
    'height': {'imperial': '10-12', 'metric': '25-30'},
    'reference_image_id': 'KWdLHmOqc',
  };

  test('Breed.fromJson membaca field dan menyusun URL gambar', () {
    final breed = Breed.fromJson(sampleJson);

    expect(breed.name, 'Abyssinian');
    expect(breed.weightMetric, '3.6-5.4');
    expect(breed.breedGroup, 'Short-haired');
    expect(breed.imageUrl, 'https://cdn2.thecatapi.com/images/KWdLHmOqc.jpg');
  });

  test('fetchBreeds mengembalikan daftar saat status 200', () async {
    final client = MockClient(
      (request) async => http.Response(jsonEncode([sampleJson]), 200),
    );
    final service = CatApiService(client: client);

    final breeds = await service.fetchBreeds();

    expect(breeds.length, 1);
    expect(breeds.first.id, 'abys');
  });

  test('fetchBreeds melempar ApiException saat status bukan 200', () async {
    final client = MockClient((request) async => http.Response('error', 500));
    final service = CatApiService(client: client);

    expect(service.fetchBreeds(), throwsA(isA<ApiException>()));
  });
}