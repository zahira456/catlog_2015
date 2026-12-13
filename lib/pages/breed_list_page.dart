import 'package:flutter/material.dart';

import '../models/breed.dart';
import '../services/cat_api_service.dart';
import '../widgets/breed_image.dart';
import 'breed_detail_page.dart';
import 'profile_page.dart';

/// Daftar ras dengan empat keadaan data.
/// Di Tahap 3 pemanggilan service dipindah ke Provider.
class BreedListPage extends StatefulWidget {
  final String email; // dikirim dari halaman login lewat constructor

  const BreedListPage({super.key, required this.email});

  @override
  State<BreedListPage> createState() => _BreedListPageState();
}

class _BreedListPageState extends State<BreedListPage> {
  final _service = CatApiService();
  late Future<List<Breed>> _futureBreeds;

  @override
  void initState() {
    super.initState();
    _futureBreeds = _service.fetchBreeds();
  }

  void _retry() {
    setState(() {
      _futureBreeds = _service.fetchBreeds();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ras Kucing'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Profil',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProfilePage(email: widget.email),
              ),
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<Breed>>(
        future: _futureBreeds,
        builder: (context, snapshot) {
          // 1. Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // 2. Error + tombol coba lagi
          if (snapshot.hasError) {
            return _ErrorView(
              message: snapshot.error.toString(),
              onRetry: _retry,
            );
          }
          // 3. Kosong
          final breeds = snapshot.data ?? [];
          if (breeds.isEmpty) {
            return const Center(child: Text('Belum ada data ras kucing.'));
          }
          // 4. Data
          return ListView.builder(
            itemCount: breeds.length,
            itemBuilder: (context, index) => _BreedTile(breed: breeds[index]),
          );
        },
      ),
    );
  }
}

class _BreedTile extends StatelessWidget {
  final Breed breed;
  const _BreedTile({required this.breed});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      // Hero: tag harus sama dengan tag di halaman detail.
      leading: Hero(
        tag: 'breed-image-${breed.id}',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: BreedImage(url: breed.imageUrl, width: 56, height: 56),
        ),
      ),
      title: Text(breed.name),
      subtitle: Text('Asal: ${breed.origin}'),
      trailing: const Icon(Icons.chevron_right),
      // Seluruh objek Breed dikirim lewat constructor (W1).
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