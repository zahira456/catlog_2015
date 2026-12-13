import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/login_page.dart';
import 'providers/breed_provider.dart';
import 'providers/favorite_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        // lazy: false -> data mulai dimuat saat aplikasi dibuka,
        // jadi sudah siap ketika pengguna selesai login.
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => BreedProvider()..loadBreeds(),
        ),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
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
      ),
      home: const LoginPage(),
    );
  }
}
