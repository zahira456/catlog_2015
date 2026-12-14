import 'package:firebase_auth/firebase_auth.dart';

/// Data pengguna yang dibutuhkan aplikasi (tanpa tipe Firebase),
/// sehingga halaman dan test tidak bergantung langsung pada Firebase.
class AuthUser {
  final String uid;
  final String email;

  const AuthUser({required this.uid, required this.email});
}

/// Error dengan pesan berbahasa Indonesia yang siap ditampilkan.
class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}

/// Kontrak autentikasi. Halaman memakai kontrak ini; saat test dipakai
/// versi palsu, saat aplikasi berjalan dipakai FirebaseAuthService.
abstract class AuthService {
  Stream<AuthUser?> authStateChanges();
  AuthUser? get currentUser;
  Future<void> register(String email, String password);
  Future<void> login(String email, String password);
  Future<void> logout();
}

/// Menerjemahkan kode error Firebase menjadi pesan yang dimengerti pengguna.
String translateAuthError(String code) {
  switch (code) {
    case 'invalid-email':
      return 'Format email tidak valid.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'Email atau password salah.';
    case 'email-already-in-use':
      return 'Email sudah terdaftar. Silakan masuk.';
    case 'weak-password':
      return 'Password terlalu lemah. Gunakan minimal 6 karakter.';
    case 'network-request-failed':
      return 'Tidak ada koneksi internet.';
    case 'too-many-requests':
      return 'Terlalu banyak percobaan. Coba lagi beberapa saat.';
    case 'user-disabled':
      return 'Akun ini dinonaktifkan.';
    default:
      return 'Terjadi kesalahan ($code). Coba lagi.';
  }
}

/// Implementasi nyata dengan Firebase Authentication (W7).
class FirebaseAuthService implements AuthService {
  final FirebaseAuth _auth;

  FirebaseAuthService({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  AuthUser? _toAuthUser(User? user) {
    if (user == null) return null;
    return AuthUser(uid: user.uid, email: user.email ?? '-');
  }

  @override
  Stream<AuthUser?> authStateChanges() =>
      _auth.authStateChanges().map(_toAuthUser);

  @override
  AuthUser? get currentUser => _toAuthUser(_auth.currentUser);

  @override
  Future<void> register(String email, String password) {
    return _run(() async {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    });
  }

  @override
  Future<void> login(String email, String password) {
    return _run(() async {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    });
  }

  @override
  Future<void> logout() => _auth.signOut();

  /// Satu tempat untuk menangkap error Firebase dan menerjemahkannya.
  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw AuthException(translateAuthError(e.code));
    } catch (_) {
      throw AuthException('Terjadi kesalahan. Coba lagi.');
    }
  }
}