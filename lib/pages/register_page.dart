import 'package:flutter/material.dart';

import '../widgets/auth_form.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar')),
      body: AuthForm(
        submitLabel: 'Daftar',
        onSubmit: () {
          final messenger = ScaffoldMessenger.of(context);
          Navigator.of(context).pop();
          messenger.showSnackBar(
            const SnackBar(
              content: Text('Form valid. Silakan masuk untuk mencoba katalog.'),
            ),
          );
        },
      ),
    );
  }
}
