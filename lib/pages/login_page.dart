import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../widgets/auth_form.dart';
import 'register_page.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Masuk')),
      body: AuthForm(
        submitLabel: 'Masuk',
        onSubmit: context.read<AuthService>().signIn,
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
