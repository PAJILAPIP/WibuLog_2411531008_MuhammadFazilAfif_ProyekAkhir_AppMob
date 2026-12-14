import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'providers/favorite_provider.dart';
import 'providers/theme_provider.dart';
import 'services/tenrai_service.dart';
import 'services/watchlist_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final themeMode = await ThemeProvider.loadMode();
  runApp(WibuLogApp(initialThemeMode: themeMode));
}

class WibuLogApp extends StatelessWidget {
  const WibuLogApp({
    super.key,
    this.tenraiService,
    this.initialThemeMode = ThemeMode.system,
  });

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
    return MultiProvider(
      providers: [
        Provider(create: (_) => WatchlistDatabase()),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider(initialThemeMode)),
      ],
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
        child: LoginPage(
          home: HomePage(service: tenraiService ?? TenraiService()),
        ),
      ),
    );
  }
}
