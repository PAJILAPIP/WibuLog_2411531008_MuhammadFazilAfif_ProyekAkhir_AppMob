import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorite_provider.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.animeId});

  final int animeId;

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.watch<FavoriteProvider>().isFavorite(animeId);

    return IconButton.filledTonal(
      isSelected: isFavorite,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          key: ValueKey(isFavorite),
        ),
      ),
      tooltip: isFavorite ? 'Hapus dari favorit' : 'Tambah ke favorit',
      onPressed: () {
        context.read<FavoriteProvider>().toggleFavorite(animeId);
      },
    );
  }
}
