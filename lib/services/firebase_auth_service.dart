import 'package:firebase_auth/firebase_auth.dart';
import 'package:resepku/services/auth_service.dart';

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  AuthUser _mapUser(User user) =>
      AuthUser(id: user.uid, email: user.email ?? '');

  @override
  Stream<AuthUser?> get authStateChanges =>
      _auth.authStateChanges().map(
        (user) => user == null ? null : _mapUser(user),
      );

  @override
  AuthUser? get currentUser {
    final user = _auth.currentUser;
    return user == null ? null : _mapUser(user);
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) throw StateError('Firebase tidak mengembalikan akun.');
      return _mapUser(user);
    } on FirebaseAuthException catch (error) {
      throw AuthException(messageFor(error.code));
    }
  }

  @override
  Future<AuthUser> createAccount({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) throw StateError('Firebase tidak mengembalikan akun.');
      return _mapUser(user);
    } on FirebaseAuthException catch (error) {
      throw AuthException(messageFor(error.code));
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (error) {
      throw AuthException(messageFor(error.code));
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  static String messageFor(String code) {
    return switch (code) {
      'invalid-email' => 'Format email tidak valid.',
      'invalid-credential' || 'wrong-password' || 'user-not-found' =>
        'Email atau password salah.',
      'user-disabled' => 'Akun ini dinonaktifkan.',
      'operation-not-allowed' =>
        'Login email/password belum diaktifkan di Firebase Console.',
      'email-already-in-use' => 'Email sudah terdaftar. Silakan masuk.',
      'weak-password' => 'Password terlalu lemah (minimal 6 karakter).',
      'too-many-requests' =>
        'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.',
      'network-request-failed' => 'Tidak ada koneksi internet.',
      'invalid-api-key' =>
        'API key Firebase tidak valid. Periksa konfigurasi Firebase.',
      _ => 'Terjadi kesalahan ($code).',
    };
  }
}
