import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'providers/favorite_provider.dart';
import 'providers/theme_provider.dart';
import 'services/auth_service.dart';
import 'services/tenrai_service.dart';
import 'services/watchlist_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final themeMode = await ThemeProvider.loadMode();
  final authService = await _initializeAuth();
  runApp(WibuLogApp(authService: authService, initialThemeMode: themeMode));
}

Future<AuthService?> _initializeAuth() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;

  try {
    await Firebase.initializeApp();
    return FirebaseAuthService(FirebaseAuth.instance);
  } catch (_) {
    return null;
  }
}

class WibuLogApp extends StatelessWidget {
  const WibuLogApp({
    super.key,
    this.authService,
    this.tenraiService,
    this.initialThemeMode = ThemeMode.system,
  });

  final AuthService? authService;
  final TenraiService? tenraiService;
  final ThemeMode initialThemeMode;

  static ThemeData _theme(Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF6246C6),
        brightness: brightness,
      ),
      fontFamily: 'Poppins',
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = authService;

    return MultiProvider(
      providers: [
        if (auth != null) Provider<AuthService>.value(value: auth),
        Provider(create: (_) => WatchlistDatabase()),
        ChangeNotifierProvider(create: (_) => ThemeProvider(initialThemeMode)),
      ],
      child: StreamBuilder<User?>(
        stream: auth?.authStateChanges,
        builder: (context, snapshot) {
          return ChangeNotifierProvider(
            key: ValueKey(snapshot.data?.uid),
            create: (_) => FavoriteProvider(),
            child: Consumer<ThemeProvider>(
              builder: (context, themeProvider, home) {
                return MaterialApp(
                  title: 'WibuLog 1008',
                  debugShowCheckedModeBanner: false,
                  theme: _theme(Brightness.light),
                  darkTheme: _theme(Brightness.dark),
                  themeMode: themeProvider.mode,
                  home: home,
                );
              },
              child: _initialPage(auth, snapshot),
            ),
          );
        },
      ),
    );
  }

  Widget _initialPage(AuthService? auth, AsyncSnapshot<User?> snapshot) {
    if (auth == null || snapshot.hasError) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              auth == null
                  ? 'Hubungkan Firebase untuk WibuLog di Android, lalu jalankan ulang.'
                  : 'Gagal memeriksa sesi. Buka ulang WibuLog.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final user = snapshot.data;
    if (user == null) return const LoginPage();

    return HomePage(
      service: tenraiService ?? TenraiService(),
      email: user.email,
    );
  }
}
