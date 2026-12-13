import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/breed.dart';
import '../providers/favorite_provider.dart';
import '../widgets/breed_gallery.dart';
import '../widgets/breed_image.dart';

/// Menerima satu objek Breed lewat constructor (W1).
/// Status favorit dibaca dari FavoriteProvider yang sama dengan daftar (W3).
class BreedDetailPage extends StatelessWidget {
  final Breed breed;

  const BreedDetailPage({super.key, required this.breed});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isFav = context.watch<FavoriteProvider>().isFavorite(breed.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(breed.name),
        actions: [
          IconButton(
            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
            color: isFav ? Colors.red : null,
            tooltip: isFav ? 'Hapus dari favorit' : 'Tambah ke favorit',
            onPressed: () => context.read<FavoriteProvider>().toggle(breed),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'breed-image-${breed.id}',
              child: BreedImage(
                url: breed.imageUrl,
                width: double.infinity,
                height: 280,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(breed.name, style: textTheme.headlineSmall),
                  if (breed.altNames != '-' && breed.altNames.isNotEmpty)
                    Text('Nama lain: ${breed.altNames}'),
                  const SizedBox(height: 16),
                  _InfoRow(label: 'Asal', value: breed.origin),
                  _InfoRow(label: 'Kelompok', value: breed.breedGroup),
                  _InfoRow(label: 'Berat', value: '${breed.weightMetric} kg'),
                  _InfoRow(label: 'Tinggi', value: '${breed.heightMetric} cm'),
                  _InfoRow(
                      label: 'Usia hidup', value: '${breed.lifeSpan} tahun'),
                  const SizedBox(height: 16),
                  Text('Temperamen', style: textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: breed.temperament
                        .split(',')
                        .map((t) => Chip(label: Text(t.trim())))
                        .toList(),
                  ),
                  if (breed.description.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text('Deskripsi', style: textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(breed.description),
                  ],
                  if (breed.history.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text('Sejarah', style: textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(breed.history),
                  ],
                  const SizedBox(height: 16),
                  Text('Galeri', style: textTheme.titleMedium),
                  const SizedBox(height: 8),
                  BreedGallery(breedId: breed.id),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}