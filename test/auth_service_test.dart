import 'package:flutter_test/flutter_test.dart';
import 'package:resepku/services/firebase_auth_service.dart';

void main() {
  test('invalid credentials share a generic message', () {
    const expected = 'Email atau password salah.';
    expect(FirebaseAuthService.messageFor('invalid-credential'), expected);
    expect(FirebaseAuthService.messageFor('wrong-password'), expected);
    expect(FirebaseAuthService.messageFor('user-not-found'), expected);
  });

  test('Firebase setup and account errors are actionable', () {
    expect(
      FirebaseAuthService.messageFor('invalid-api-key'),
      contains('API key Firebase tidak valid'),
    );
    expect(
      FirebaseAuthService.messageFor('operation-not-allowed'),
      contains('belum diaktifkan'),
    );
    expect(
      FirebaseAuthService.messageFor('email-already-in-use'),
      contains('sudah terdaftar'),
    );
  });

  test('unknown Firebase errors keep their code in the message', () {
    expect(
      FirebaseAuthService.messageFor('future-error'),
      'Terjadi kesalahan (future-error).',
    );
  });
}
