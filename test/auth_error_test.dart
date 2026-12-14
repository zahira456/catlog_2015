import 'package:flutter_test/flutter_test.dart';

import 'package:catlog_2015/services/auth_service.dart';

void main() {
  test('kode error Firebase diterjemahkan ke bahasa Indonesia', () {
    expect(translateAuthError('wrong-password'), 'Email atau password salah.');
    expect(translateAuthError('invalid-credential'),
        'Email atau password salah.');
    expect(translateAuthError('email-already-in-use'),
        contains('sudah terdaftar'));
    expect(translateAuthError('weak-password'), contains('minimal 6'));
    expect(translateAuthError('network-request-failed'),
        'Tidak ada koneksi internet.');
  });

  test('kode yang tidak dikenal tetap menghasilkan pesan yang aman', () {
    final pesan = translateAuthError('kode-aneh');

    expect(pesan, contains('kode-aneh'));
  });
}