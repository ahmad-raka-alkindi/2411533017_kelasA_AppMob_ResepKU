class AuthUser {
  const AuthUser({required this.id, required this.email});

  final String id;
  final String email;
}

abstract interface class AuthService {
  Stream<AuthUser?> get authStateChanges;
  AuthUser? get currentUser;

  Future<AuthUser> signIn({required String email, required String password});
  Future<AuthUser> createAccount({
    required String email,
    required String password,
  });
  Future<void> sendPasswordReset(String email);
  Future<void> signOut();
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
