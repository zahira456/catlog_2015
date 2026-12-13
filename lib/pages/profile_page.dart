import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorite_provider.dart';
import '../widgets/breed_image.dart';
import 'breed_detail_page.dart';
import 'login_page.dart';

/// Halaman profil: email (dari constructor) dan daftar favorit (dari provider).
/// Tahap 5 menambah pengaturan di shared_preferences.
/// Tahap 7 mengganti logout dengan FirebaseAuth.signOut().
class ProfilePage extends StatelessWidget {
  final String email;

  const ProfilePage({super.key, required this.email});

  void _logout(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoriteProvider>().favorites;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 16),
          const Center(
            child: CircleAvatar(
              radius: 40,
              child: Icon(Icons.person, size: 40),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(email, style: Theme.of(context).textTheme.titleMedium),
          ),
          const SizedBox(height: 24),
          Text(
            'Ras favorit (${favorites.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (favorites.isEmpty)
            const Text('Belum ada favorit. Ketuk ikon hati pada daftar ras.')
          else
            ...favorites.map(
              (breed) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: BreedImage(url: breed.imageUrl, width: 48, height: 48),
                ),
                title: Text(breed.name),
                subtitle: Text(breed.origin),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BreedDetailPage(breed: breed),
                  ),
                ),
              ),
            ),
          const Divider(height: 32),
          const ListTile(
            leading: Icon(Icons.settings),
            title: Text('Pengaturan'),
            subtitle: Text('Segera hadir'),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Keluar'),
            onTap: () => _logout(context),
          ),
        ],
      ),
    );
  }
}