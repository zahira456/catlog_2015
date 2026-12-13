import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:catlog_2015/providers/breed_provider.dart';
import 'package:catlog_2015/services/cat_api_service.dart';

Map<String, dynamic> _breedJson(String id, String origin) =>
    {'id': id, 'name': 'Ras $id', 'origin': origin};

void main() {
  test('loadBreeds sukses, lalu filter asal bekerja', () async {
    final client = MockClient(
      (request) async => http.Response(
        jsonEncode([
          _breedJson('a', 'Egypt'),
          _breedJson('b', 'Japan'),
          _breedJson('c', 'Egypt'),
        ]),
        200,
      ),
    );
    final provider = BreedProvider(service: CatApiService(client: client));

    await provider.loadBreeds();

    expect(provider.status, LoadStatus.success);
    expect(provider.origins, ['Egypt', 'Japan']);
    expect(provider.filteredBreeds.length, 3);

    provider.setOrigin('Egypt');
    expect(provider.filteredBreeds.length, 2);

    provider.setOrigin(null);
    expect(provider.filteredBreeds.length, 3);
  });

  test('loadBreeds gagal mengubah status menjadi error', () async {
    final client = MockClient((request) async => http.Response('x', 500));
    final provider = BreedProvider(service: CatApiService(client: client));

    await provider.loadBreeds();

    expect(provider.status, LoadStatus.error);
    expect(provider.errorMessage, isNotEmpty);
  });
}