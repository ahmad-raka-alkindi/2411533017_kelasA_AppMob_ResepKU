import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resepku/pages/home_page.dart';
import 'package:resepku/pages/login_page.dart';
import 'package:resepku/services/auth_service.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key, required this.authService});

  final AuthService authService;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Stream<AuthUser?> _authChanges;

  @override
  void initState() {
    super.initState();
    _authChanges = widget.authService.authStateChanges;
  }

  @override
  Widget build(BuildContext context) {
    return Provider<AuthService>.value(
      value: widget.authService,
      child: StreamBuilder<AuthUser?>(
        stream: _authChanges,
        initialData: widget.authService.currentUser,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Text('Gagal memeriksa sesi akun: ${snapshot.error}'),
              ),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return snapshot.data == null
              ? LoginPage(authService: widget.authService)
              : const HomePage();
        },
      ),
    );
  }
}
