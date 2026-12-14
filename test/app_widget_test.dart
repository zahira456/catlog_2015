import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catlog_2015/models/breed.dart';
import 'package:catlog_2015/pages/auth_gate.dart';
import 'package:catlog_2015/pages/login_page.dart';
import 'package:catlog_2015/providers/breed_provider.dart';
import 'package:catlog_2015/providers/favorite_provider.dart';
import 'package:catlog_2015/providers/settings_provider.dart';
import 'package:catlog_2015/services/auth_service.dart';
import 'package:catlog_2015/services/cat_api_service.dart';
import 'package:catlog_2015/services/favorite_database.dart';

/// Autentikasi palsu: tidak memakai Firebase dan tidak butuh jaringan.
class FakeAuthService implements AuthService {
  final StreamController<AuthUser?> _controller =
      StreamController<AuthUser?>.broadcast();
  AuthUser? _user;

  FakeAuthService({AuthUser? initialUser}) : _user = initialUser;

  @override
  Stream<AuthUser?> authStateChanges() async* {
    yield _user;
    yield* _controller.stream;
  }

  @override
  AuthUser? get currentUser => _user;

  @override
  Future<void> login(String email, String password) async {
    if (password != 'benar123') {
      throw AuthException('Email atau password salah.');
    }
    _user = AuthUser(uid: '1', email: email);
    _controller.add(_user);
  }

  @override
  Future<void> register(String email, String password) => login(email, password);

  @override
  Future<void> logout() async {
    _user = null;
    _controller.add(null);
  }
}

/// Penyimpanan favorit palsu di memori.
class _FakeStore implements FavoriteStore {
  @override
  Future<List<Breed>> getAll() async => [];

  @override
  Future<void> insert(Breed breed) async {}

  @override
  Future<void> delete(String breedId) async {}
}

void main() {
  testWidgets('LoginPage menampilkan pesan validasi saat form kosong',
      (tester) async {
    await tester.pumpWidget(
      Provider<AuthService>.value(
        value: FakeAuthService(),
        child: const MaterialApp(home: LoginPage()),
      ),
    );

    await tester.tap(find.text('Masuk'));
    await tester.pump();

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Password wajib diisi'), findsOneWidget);
  });

  testWidgets('LoginPage menampilkan pesan error saat password salah',
      (tester) async {
    await tester.pumpWidget(
      Provider<AuthService>.value(
        value: FakeAuthService(),
        child: const MaterialApp(home: LoginPage()),
      ),
    );

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'), 'uji@contoh.com');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'), 'salah123');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Email atau password salah.'), findsOneWidget);
  });

  testWidgets('AuthGate menampilkan login saat belum masuk', (tester) async {
    await tester.pumpWidget(
      Provider<AuthService>.value(
        value: FakeAuthService(),
        child: const MaterialApp(home: AuthGate()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum punya akun? Daftar'), findsOneWidget);
  });

  testWidgets('AuthGate menampilkan daftar ras saat sudah masuk',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    // API palsu: dua ras tanpa gambar, jadi tidak ada permintaan gambar.
    final client = MockClient(
      (request) async => http.Response(
        jsonEncode([
          {'id': 'abys', 'name': 'Abyssinian', 'origin': 'Egypt'},
          {'id': 'beng', 'name': 'Bengal', 'origin': 'United States'},
        ]),
        200,
      ),
    );
    final breedProvider =
        BreedProvider(service: CatApiService(client: client))..loadBreeds();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AuthService>.value(
            value: FakeAuthService(
              initialUser: const AuthUser(uid: '1', email: 'uji@contoh.com'),
            ),
          ),
          ChangeNotifierProvider<BreedProvider>.value(value: breedProvider),
          ChangeNotifierProvider(
            create: (_) => FavoriteProvider(store: _FakeStore()),
          ),
          ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
        ],
        child: const MaterialApp(home: AuthGate()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ras Kucing'), findsOneWidget);
    expect(find.text('Abyssinian'), findsOneWidget);
    expect(find.text('Bengal'), findsOneWidget);
  });
}