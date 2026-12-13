import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/breed.dart';
import '../providers/breed_provider.dart';
import '../providers/favorite_provider.dart';
import '../widgets/breed_image.dart';
import 'breed_detail_page.dart';
import 'profile_page.dart';

/// Sekarang StatelessWidget: semua state ada di provider.
class BreedListPage extends StatelessWidget {
  final String email; // dikirim dari halaman login lewat constructor

  const BreedListPage({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    // watch: widget dibangun ulang setiap provider memanggil notifyListeners().
    final provider = context.watch<BreedProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ras Kucing'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Profil',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProfilePage(email: email)),
            ),
          ),
        ],
      ),
      body: _buildBody(context, provider),
    );
  }

  Widget _buildBody(BuildContext context, BreedProvider provider) {
    switch (provider.status) {
      // 1. Loading
      case LoadStatus.loading:
        return const Center(child: CircularProgressIndicator());

      // 2. Error + tombol coba lagi
      case LoadStatus.error:
        return _ErrorView(
          message: provider.errorMessage,
          // read: hanya memanggil aksi, tidak perlu membangun ulang.
          onRetry: () => context.read<BreedProvider>().loadBreeds(),
        );

      case LoadStatus.success:
        // 3. Kosong
        if (provider.filteredBreeds.isEmpty && provider.origins.isEmpty) {
          return const Center(child: Text('Belum ada data ras kucing.'));
        }
        // 4. Data
        final breeds = provider.filteredBreeds;
        return Column(
          children: [
            _OriginFilter(provider: provider),
            Expanded(
              child: ListView.builder(
                itemCount: breeds.length,
                itemBuilder: (context, index) =>
                    _BreedTile(breed: breeds[index]),
              ),
            ),
          ],
        );
    }
  }
}

class _OriginFilter extends StatelessWidget {
  final BreedProvider provider;
  const _OriginFilter({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: DropdownButtonFormField<String?>(
        initialValue: provider.selectedOrigin,
        decoration: const InputDecoration(
          labelText: 'Negara asal',
          border: OutlineInputBorder(),
          isDense: true,
        ),
        items: [
          const DropdownMenuItem<String?>(
            value: null,
            child: Text('Semua negara'),
          ),
          ...provider.origins.map(
            (o) => DropdownMenuItem<String?>(value: o, child: Text(o)),
          ),
        ],
        onChanged: (value) => context.read<BreedProvider>().setOrigin(value),
      ),
    );
  }
}

class _BreedTile extends StatelessWidget {
  final Breed breed;
  const _BreedTile({required this.breed});

  @override
  Widget build(BuildContext context) {
    final isFav = context.watch<FavoriteProvider>().isFavorite(breed.id);

    return ListTile(
      leading: Hero(
        tag: 'breed-image-${breed.id}',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: BreedImage(url: breed.imageUrl, width: 56, height: 56),
        ),
      ),
      title: Text(breed.name),
      subtitle: Text('Asal: ${breed.origin}'),
      trailing: IconButton(
        icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
        color: isFav ? Colors.red : null,
        tooltip: isFav ? 'Hapus dari favorit' : 'Tambah ke favorit',
        onPressed: () => context.read<FavoriteProvider>().toggle(breed),
      ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BreedDetailPage(breed: breed)),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
