import 'package:flutter/material.dart';

/// Gambar jaringan yang dipakai ulang di daftar dan detail.
/// Memenuhi W2: loadingBuilder dan errorBuilder.
class BreedImage extends StatelessWidget {
  final String? url;
  final double? width;
  final double? height;

  const BreedImage({super.key, required this.url, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    final imageUrl = url;
    if (imageUrl == null) {
      return SizedBox(
        width: width,
        height: height,
        child: const Center(child: Icon(Icons.pets)),
      );
    }
    return Image.network(
      imageUrl,
      width: width,
      height: height,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return SizedBox(
          width: width,
          height: height,
          child: const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => SizedBox(
        width: width,
        height: height,
        child: const Center(child: Icon(Icons.broken_image)),
      ),
    );
  }
}