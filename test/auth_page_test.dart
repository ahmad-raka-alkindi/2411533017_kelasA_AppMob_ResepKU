import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resepku/pages/login_page.dart';

import 'fakes.dart';

void main() {
  testWidgets('wrong password shows a generic authentication error', (
    tester,
  ) async {
    final auth = FakeAuthService();
    addTearDown(auth.close);

    await tester.pumpWidget(
      MaterialApp(home: LoginPage(authService: auth)),
    );
    await tester.enterText(find.byType(TextFormField).first, 'cook@example.com');
    await tester.enterText(find.byType(TextFormField).last, 'wrong-password');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Email atau password salah.'), findsOneWidget);
    expect(auth.signedInUser, isNull);
  });

  testWidgets('password reset validates email and uses a generic confirmation', (
    tester,
  ) async {
    final auth = FakeAuthService();
    addTearDown(auth.close);

    await tester.pumpWidget(
      MaterialApp(home: LoginPage(authService: auth)),
    );

    await tester.tap(find.text('Lupa kata sandi?'));
    await tester.pumpAndSettle();
    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(auth.passwordResetEmails, isEmpty);

    await tester.enterText(find.byType(TextFormField).first, 'cook@example.com');
    await tester.tap(find.text('Lupa kata sandi?'));
    await tester.pumpAndSettle();

    expect(auth.passwordResetEmails, ['cook@example.com']);
    expect(
      find.text('Jika email terdaftar, tautan reset sudah dikirim.'),
      findsOneWidget,
    );
  });

  testWidgets('registration hides password reset and calls the auth fake', (
    tester,
  ) async {
    final auth = FakeAuthService();
    addTearDown(auth.close);

    await tester.pumpWidget(
      MaterialApp(home: LoginPage(authService: auth)),
    );
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Lupa kata sandi?'), findsNothing);
    await tester.enterText(find.byType(TextFormField).first, 'cook@example.com');
    await tester.enterText(find.byType(TextFormField).last, 'password123');
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(auth.lastCreatedEmail, 'cook@example.com');
  });
}
