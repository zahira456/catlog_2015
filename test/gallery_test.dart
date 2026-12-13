import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:catlog_2015/services/cat_api_service.dart';

void main() {
  test('fetchBreedImages mengembalikan daftar URL foto', () async {
    final client = MockClient((request) async {
      expect(request.url.queryParameters['breed_ids'], 'abys');
      return http.Response(
        jsonEncode([
          {'id': '1', 'url': 'https://example.com/1.jpg'},
          {'id': '2', 'url': 'https://example.com/2.jpg'},
        ]),
        200,
      );
    });
    final service = CatApiService(client: client);

    final urls = await service.fetchBreedImages('abys');

    expect(urls, ['https://example.com/1.jpg', 'https://example.com/2.jpg']);
  });

  test('status 403 menghasilkan ApiException tentang API key', () async {
    final client = MockClient((request) async => http.Response('x', 403));
    final service = CatApiService(client: client);

    expect(
      service.fetchBreeds(),
      throwsA(
        isA<ApiException>().having((e) => e.message, 'message', contains('API key')),
      ),
    );
  });
}