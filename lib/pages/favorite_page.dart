import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorite_provider.dart';
import '../widgets/anime_grid.dart';

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoriteProvider>().favorites;

    if (favorites.isEmpty) {
      return const Center(child: Text('Belum ada anime favorit.'));
    }

    return AnimeGrid(anime: favorites);
  }
}
