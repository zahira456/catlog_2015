import 'package:flutter/material.dart';

import '../models/breed.dart';
import '../services/cat_api_service.dart';

/// Tahap 1: daftar ras dengan empat keadaan data
/// (loading, data, kosong, error + coba lagi).
/// Di Tahap 3 pemanggilan service dipindah ke Provider.
class BreedListPage extends StatefulWidget {
  const BreedListPage({super.key});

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
      appBar: AppBar(title: const Text('Ras Kucing')),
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
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 56,
          height: 56,
          child: breed.imageUrl == null
              ? const Icon(Icons.pets)
              : Image.network(
                  breed.imageUrl!,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.broken_image),
                ),
        ),
      ),
      title: Text(breed.name),
      subtitle: Text('Asal: ${breed.origin}'),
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