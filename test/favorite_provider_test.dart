import 'package:flutter_test/flutter_test.dart';

import 'package:catlog_2015/models/breed.dart';
import 'package:catlog_2015/providers/favorite_provider.dart';

void main() {
  test('toggle menambah lalu menghapus favorit', () {
    final provider = FavoriteProvider();
    final breed = Breed.fromJson({'id': 'abys', 'name': 'Abyssinian'});

    expect(provider.isFavorite('abys'), false);

    provider.toggle(breed);
    expect(provider.isFavorite('abys'), true);
    expect(provider.count, 1);

    provider.toggle(breed);
    expect(provider.isFavorite('abys'), false);
    expect(provider.count, 0);
  });

  test('toggle memanggil notifyListeners', () {
    final provider = FavoriteProvider();
    var dipanggil = 0;
    provider.addListener(() => dipanggil++);

    provider.toggle(Breed.fromJson({'id': 'abys', 'name': 'Abyssinian'}));

    expect(dipanggil, 1);
  });
}