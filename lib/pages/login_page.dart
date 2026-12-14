import 'package:flutter/material.dart';

import '../widgets/auth_form.dart';
import 'register_page.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key, required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Masuk')),
      body: AuthForm(
        submitLabel: 'Masuk',
        onSubmit: () {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => home),
          );
        },
        footer: TextButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const RegisterPage()),
            );
          },
          child: const Text('Belum punya akun? Daftar'),
        ),
      ),
    );
  }
}
