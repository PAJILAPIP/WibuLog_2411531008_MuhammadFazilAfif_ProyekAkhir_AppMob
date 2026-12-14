import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'providers/favorite_provider.dart';
import 'services/tenrai_service.dart';

void main() {
  runApp(const WibuLogApp());
}

class WibuLogApp extends StatelessWidget {
  const WibuLogApp({super.key, this.tenraiService});

  final TenraiService? tenraiService;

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
      providers: [ChangeNotifierProvider(create: (_) => FavoriteProvider())],
      child: MaterialApp(
        title: 'WibuLog 1008',
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: LoginPage(
          home: HomePage(service: tenraiService ?? TenraiService()),
        ),
      ),
    );
  }
}
