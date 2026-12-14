import 'package:flutter/material.dart';

import '../models/anime.dart';
import '../widgets/anime_poster.dart';
import '../widgets/favorite_button.dart';

class AnimeDetailPage extends StatelessWidget {
  const AnimeDetailPage({super.key, required this.anime});

  final Anime anime;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final synopsis = anime.synopsis?.trim() ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail anime'),
        actions: [FavoriteButton(animeId: anime.id)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: SizedBox(
              width: 180,
              height: 255,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AnimePoster(anime: anime),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(anime.title, style: textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'Skor ${anime.score ?? '-'}  •  Episode ${anime.episodes ?? '-'}',
          ),
          const SizedBox(height: 16),
          Text('Sinopsis', style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(synopsis.isEmpty ? 'Sinopsis belum tersedia.' : synopsis),
        ],
      ),
    );
  }
}
