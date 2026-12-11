import 'package:flutter/material.dart';

import 'pages/setup_page.dart';

void main() {
  runApp(const WibuLogApp());
}

class WibuLogApp extends StatelessWidget {
  const WibuLogApp({super.key});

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
    return MaterialApp(
      title: 'WibuLog 1008',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: const SetupPage(),
    );
  }
}
