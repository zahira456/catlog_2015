import 'package:flutter/material.dart';

import 'login_page.dart';

/// Halaman profil dan pengaturan.
/// Tahap 5 menambah pengaturan yang disimpan di shared_preferences.
/// Tahap 7 mengganti logout dengan FirebaseAuth.signOut().
class ProfilePage extends StatelessWidget {
  final String email; // dikirim lewat constructor (W1)

  const ProfilePage({super.key, required this.email});

  void _logout(BuildContext context) {
    // pushAndRemoveUntil dengan (route) => false: seluruh tumpukan halaman
    // dibuang, sehingga setelah logout tombol Back tidak kembali ke aplikasi.
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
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
          const ListTile(
            leading: Icon(Icons.settings),
            title: Text('Pengaturan'),
            subtitle: Text('Segera hadir'),
          ),
          const Divider(),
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