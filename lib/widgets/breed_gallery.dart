import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/breed_provider.dart';
import 'breed_image.dart';

/// Galeri foto satu ras. Empat keadaan: loading, data, kosong, error + coba lagi.
class BreedGallery extends StatefulWidget {
  final String breedId;

  const BreedGallery({super.key, required this.breedId});

  @override
  State<BreedGallery> createState() => _BreedGalleryState();
}

class _BreedGalleryState extends State<BreedGallery> {
  late Future<List<String>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = context.read<BreedProvider>().loadGallery(widget.breedId);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<String>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 160,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(snapshot.error.toString()),
              TextButton.icon(
                onPressed: () => setState(_load),
                icon: const Icon(Icons.refresh),
                label: const Text('Coba lagi'),
              ),
            ],
          );
        }
        final urls = snapshot.data ?? [];
        if (urls.isEmpty) {
          return const Text('Belum ada foto tambahan.');
        }
        return SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: urls.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) => ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: BreedImage(url: urls[index], width: 200, height: 160),
            ),
          ),
        );
      },
    );
  }
}