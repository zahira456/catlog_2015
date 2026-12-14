import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorite_provider.dart';
import '../providers/settings_provider.dart';
import '../services/auth_service.dart';
import '../widgets/breed_image.dart';
import 'breed_detail_page.dart';

/// Profil: email (constructor), favorit (provider + SQLite), pengaturan
/// (provider + shared_preferences).
class ProfilePage extends StatelessWidget {
  final String email;

  const ProfilePage({super.key, required this.email});

  Future<void> _logout(BuildContext context) async {
    final auth = context.read<AuthService>();
    final navigator = Navigator.of(context);

    await auth.logout();
    // AuthGate mendengar authStateChanges dan menampilkan halaman login.
    // Tutup halaman profil dan semua halaman di atasnya.
    navigator.popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoriteProvider>().favorites;
    final settings = context.watch<SettingsProvider>();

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
          else ...[
            const Text('Geser ke kiri untuk menghapus.'),
            const SizedBox(height: 8),
            ...favorites.map(
              (breed) => Dismissible(
                // Gesture swipe-to-delete (W6).
                key: ValueKey(breed.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 16),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) =>
                    context.read<FavoriteProvider>().remove(breed),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child:
                        BreedImage(url: breed.imageUrl, width: 48, height: 48),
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
            ),
          ],
          const Divider(height: 32),
          Text('Pengaturan', style: Theme.of(context).textTheme.titleMedium),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Mode gelap'),
            value: settings.isDark,
            onChanged: (_) => context.read<SettingsProvider>().toggleDark(),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Tampilan grid'),
            value: settings.isGrid,
            onChanged: (_) => context.read<SettingsProvider>().toggleGrid(),
          ),
          const Divider(height: 32),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.logout),
            title: const Text('Keluar'),
            onTap: () => _logout(context),
          ),
        ],
      ),
    );
  }
}