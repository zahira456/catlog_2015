import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pages/login_page.dart';
import 'providers/breed_provider.dart';
import 'providers/favorite_provider.dart';
import 'providers/settings_provider.dart';
import 'services/favorite_database.dart';

Future<void> main() async {
  // Wajib sebelum memakai plugin (shared_preferences) di dalam main().
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => BreedProvider()..loadBreeds(),
        ),
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => FavoriteProvider(store: FavoriteDatabase())..load(),
        ),
        ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
      ],
      child: const RasKucingApp(),
    ),
  );
}

class RasKucingApp extends StatelessWidget {
  const RasKucingApp({super.key});

  ThemeData _buildTheme(Brightness brightness) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF3D5A80),
        brightness: brightness,
      ),
      useMaterial3: true,
      fontFamily: 'Poppins',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<SettingsProvider>().isDark;

    return MaterialApp(
      title: 'Catlog',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: const LoginPage(),
    );
  }
}