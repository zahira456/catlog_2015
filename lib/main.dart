import 'package:flutter/material.dart';

import 'pages/breed_list_page.dart';

void main() {
  runApp(const RasKucingApp());
}

class RasKucingApp extends StatelessWidget {
  const RasKucingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RasKucing',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3D5A80)),
        useMaterial3: true,
      ),
      // Tahap 1: langsung ke daftar ras. Login ditambahkan di Tahap 2 dan 7.
      home: const BreedListPage(),
    );
  }
}