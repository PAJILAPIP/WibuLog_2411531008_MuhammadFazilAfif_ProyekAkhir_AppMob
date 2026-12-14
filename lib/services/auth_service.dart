import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthService {
  Stream<User?> get authStateChanges;

  Future<void> register(String email, String password);
  Future<void> signIn(String email, String password);
  Future<void> signOut();
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService(this._auth);

  final FirebaseAuth _auth;

  @override
  late final Stream<User?> authStateChanges = _auth.authStateChanges();

  @override
  Future<void> register(String email, String password) {
    return _run(
      () => _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      ),
    );
  }

  @override
  Future<void> signIn(String email, String password) {
    return _run(
      () => _auth.signInWithEmailAndPassword(email: email, password: password),
    );
  }

  @override
  Future<void> signOut() => _run(_auth.signOut);

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (error) {
      throw AuthException(switch (error.code) {
        'invalid-email' => 'Masukkan email yang valid.',
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => 'Email atau kata sandi salah.',
        'email-already-in-use' => 'Email sudah terdaftar. Silakan masuk.',
        'weak-password' => 'Kata sandi terlalu lemah.',
        'user-disabled' => 'Akun ini dinonaktifkan.',
        'operation-not-allowed' => 'Aktifkan Email/Password di Firebase.',
        'network-request-failed' => 'Periksa koneksi internet dan coba lagi.',
        'too-many-requests' => 'Terlalu banyak percobaan. Tunggu sebentar.',
        _ => 'Autentikasi gagal. Silakan coba lagi.',
      });
    }
  }
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;
}
