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
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) throw StateError('Firebase tidak mengembalikan akun.');
    return _mapUser(user);
  }

  @override
  Future<AuthUser> createAccount({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) throw StateError('Firebase tidak mengembalikan akun.');
    return _mapUser(user);
  }

  @override
  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  @override
  Future<void> signOut() => _auth.signOut();
}
