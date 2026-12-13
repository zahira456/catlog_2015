import 'package:flutter_test/flutter_test.dart';

import 'package:catlog_2015/providers/settings_provider.dart';

void main() {
  test('toggleGrid mengganti mode tampilan dan memanggil notifyListeners', () {
    final provider = SettingsProvider();
    var dipanggil = 0;
    provider.addListener(() => dipanggil++);

    expect(provider.isGrid, true);

    provider.toggleGrid();

    expect(provider.isGrid, false);
    expect(dipanggil, 1);
  });
}