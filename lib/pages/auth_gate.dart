import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import 'breed_list_page.dart';
import 'login_page.dart';

/// Penjaga halaman (W7): halaman utama hanya terbuka setelah login.
/// StreamBuilder mendengarkan authStateChanges, jadi login dan logout
/// otomatis mengganti halaman tanpa Navigator.push manual.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();

    return StreamBuilder<AuthUser?>(
      stream: auth.authStateChanges(),
      initialData: auth.currentUser,
      builder: (context, snapshot) {
        // Menunggu event pertama dari Firebase.
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;
        if (user == null) return const LoginPage();

        // Email dikirim lewat constructor (W1).
        return BreedListPage(email: user.email);
      },
    );
  }
}