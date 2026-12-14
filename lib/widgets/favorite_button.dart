import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/breed.dart';
import '../providers/favorite_provider.dart';

/// Tombol hati yang dipakai di daftar, grid, dan detail.
/// Animasi implisit: AnimatedSwitcher membuat ikon "membesar" saat berganti (W6).
class FavoriteButton extends StatelessWidget {
  final Breed breed;
  final bool tonal;

  const FavoriteButton({super.key, required this.breed, this.tonal = false});

  @override
  Widget build(BuildContext context) {
    final isFav = context.watch<FavoriteProvider>().isFavorite(breed.id);

    final icon = AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, animation) =>
          ScaleTransition(scale: animation, child: child),
      child: Icon(
        isFav ? Icons.favorite : Icons.favorite_border,
        key: ValueKey(isFav), // key berbeda -> Flutter menganggapnya widget baru
        color: isFav ? Colors.red : null,
      ),
    );
    final tooltip = isFav ? 'Hapus dari favorit' : 'Tambah ke favorit';
    void onPressed() => context.read<FavoriteProvider>().toggle(breed);

    if (tonal) {
      return IconButton.filledTonal(
        icon: icon,
        tooltip: tooltip,
        onPressed: onPressed,
      );
    }
    return IconButton(icon: icon, tooltip: tooltip, onPressed: onPressed);
  }
}