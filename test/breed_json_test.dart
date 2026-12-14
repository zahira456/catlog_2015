import 'package:flutter_test/flutter_test.dart';

import 'package:catlog_2015/models/breed.dart';

void main() {
  test('toJson lalu fromJson menghasilkan data yang sama', () {
    final asli = Breed.fromJson({
      'id': 'abys',
      'name': 'Abyssinian',
      'origin': 'Egypt',
      'temperament': 'Active, Energetic',
      'life_span': '14-17',
      'weight': {'metric': '3.6-5.4'},
      'height': {'metric': '25-30'},
      'image': {'url': 'https://example.com/abys.jpg'},
    });

    final kembali = Breed.fromJson(asli.toJson());

    expect(kembali.id, asli.id);
    expect(kembali.name, asli.name);
    expect(kembali.origin, asli.origin);
    expect(kembali.weightMetric, '3.6-5.4');
    expect(kembali.heightMetric, '25-30');
    expect(kembali.imageUrl, 'https://example.com/abys.jpg');
  });
}