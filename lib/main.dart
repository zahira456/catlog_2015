import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/login_page.dart';
import 'providers/breed_provider.dart';
import 'providers/favorite_provider.dart';
import 'providers/settings_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => BreedProvider()..loadBreeds(),
        ),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: const RasKucingApp(),
    ),
  );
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
        // Font kustom (didaftarkan di pubspec.yaml). W2.
        fontFamily: 'Poppins',
      ),
      home: const LoginPage(),
    );
  }
}