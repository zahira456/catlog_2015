import 'package:flutter/material.dart';

import 'pages/login_page.dart';

void main() {
  runApp(const RasKucingApp());
}

class RasKucingApp extends StatelessWidget {
  const RasKucingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Catlog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3D5A80)),
        useMaterial3: true,
      ),
      // Tahap 2: aplikasi dimulai dari login.
      // Tahap 7: diganti penjaga berbasis authStateChanges (Firebase).
      home: const LoginPage(),
    );
  }
}