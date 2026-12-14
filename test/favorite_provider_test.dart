import 'package:flutter_test/flutter_test.dart';

import 'package:catlog_2015/models/breed.dart';
import 'package:catlog_2015/providers/favorite_provider.dart';
import 'package:catlog_2015/services/favorite_database.dart';

/// Penyimpanan palsu di memori, tanpa SQLite asli.
class FakeFavoriteStore implements FavoriteStore {
  final Map<String, Breed> data = {};

  @override
  Future<List<Breed>> getAll() async => data.values.toList();

  @override
  Future<void> insert(Breed breed) async {
    data[breed.id] = breed;
  }

  @override
  Future<void> delete(String breedId) async {
    data.remove(breedId);
  }
}

void main() {
  final abys = Breed.fromJson({'id': 'abys', 'name': 'Abyssinian'});

  test('toggle menambah lalu menghapus favorit, termasuk di penyimpanan',
      () async {
    final store = FakeFavoriteStore();
    final provider = FavoriteProvider(store: store);

    expect(provider.isFavorite('abys'), false);

    await provider.toggle(abys);
    expect(provider.isFavorite('abys'), true);
    expect(provider.count, 1);
    expect(store.data.containsKey('abys'), true);

    await provider.toggle(abys);
    expect(provider.isFavorite('abys'), false);
    expect(store.data.containsKey('abys'), false);
  });

  test('toggle memanggil notifyListeners', () async {
    final provider = FavoriteProvider(store: FakeFavoriteStore());
    var dipanggil = 0;
    provider.addListener(() => dipanggil++);

    await provider.toggle(abys);

    expect(dipanggil, 1);
  });

  test('load membaca favorit yang tersimpan (data tetap ada)', () async {
    final store = FakeFavoriteStore();
    store.data['abys'] = abys;
    final provider = FavoriteProvider(store: store);

    await provider.load();

    expect(provider.count, 1);
    expect(provider.isFavorite('abys'), true);
  });
}