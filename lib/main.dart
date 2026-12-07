import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resepku/config/firebase_configuration.dart';
import 'package:resepku/data/favorite_database.dart';
import 'package:resepku/pages/auth_gate.dart';
import 'package:resepku/providers/favorite_provider.dart';
import 'package:resepku/providers/settings_provider.dart';
import 'package:resepku/services/auth_service.dart';
import 'package:resepku/services/firebase_auth_service.dart';
import 'package:resepku/services/recipe_service.dart';
import 'package:resepku/widgets/identity_footer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AuthService? authService;
  String? authError;
  final firebaseOptions = FirebaseConfiguration.options;
  if (firebaseOptions == null) {
    authError =
        'Firebase belum dikonfigurasi. Ikuti petunjuk Firebase di README.md '
        'dan jalankan ulang aplikasi dengan konfigurasi Firebase.';
  } else {
    try {
      await Firebase.initializeApp(options: firebaseOptions);
      authService = FirebaseAuthService();
    } on FirebaseException catch (error) {
      authError =
          error.message ?? 'Firebase gagal diinisialisasi (${error.code}).';
    }
  }

  final settings = SettingsProvider();
  final favorites = FavoriteProvider(FavoriteDatabase());
  await Future.wait([settings.load(), favorites.load()]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: favorites),
        Provider(
          create: (context) => RecipeService(),
          dispose: (context, service) => service.close(),
        ),
      ],
      child: ResepKuApp(authService: authService, authError: authError),
    ),
  );
}

class ResepKuApp extends StatelessWidget {
  const ResepKuApp({super.key, this.authService, this.authError});

  final AuthService? authService;
  final String? authError;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ResepKu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepOrange,
        fontFamily: 'Poppins', // didaftarkan di pubspec.yaml
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.deepOrange,
        brightness: Brightness.dark,
        fontFamily: 'Poppins',
      ),
      themeMode: context.watch<SettingsProvider>().themeMode,
      builder: (context, child) =>
          IdentityFooter(child: child!), // footer NIM & nama (Modul 6)
      home: authService == null
          ? _FirebaseSetupPage(error: authError ?? 'Firebase belum tersedia.')
          : AuthGate(authService: authService!),
    );
  }
}

class _FirebaseSetupPage extends StatelessWidget {
  const _FirebaseSetupPage({required this.error});

  final String error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 56),
                const SizedBox(height: 16),
                Text(
                  'Konfigurasi Firebase diperlukan',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(error, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                const Text(
                  'Aktifkan Email/Password di Firebase Authentication, '
                  'lengkapi konfigurasi Firebase, lalu jalankan ulang aplikasi.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
