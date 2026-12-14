import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/anime.dart';
import '../services/watchlist_database.dart';
import '../widgets/anime_poster.dart';
import '../widgets/favorite_button.dart';

class AnimeDetailPage extends StatelessWidget {
  const AnimeDetailPage({super.key, required this.anime});

  final Anime anime;

  Future<void> _saveToWatchlist(BuildContext context) async {
    final database = context.read<WatchlistDatabase>();
    var message = 'Anime tersimpan di watchlist.';

    try {
      await database.addAnime(anime);
    } catch (_) {
      message = 'Gagal menyimpan anime. Coba lagi.';
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final synopsis = anime.synopsis?.trim() ?? '';
    final watchlistSupported = context.read<WatchlistDatabase>().isSupported;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail anime'),
        actions: [FavoriteButton(anime: anime)],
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
                child: AnimePoster(imageUrl: anime.imageUrl, animeId: anime.id),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(anime.title, style: textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'Skor ${anime.score ?? '-'}  •  Episode ${anime.episodes ?? '-'}',
          ),
          if (watchlistSupported) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _saveToWatchlist(context),
              icon: const Icon(Icons.bookmark_add_outlined),
              label: const Text('Simpan ke watchlist'),
            ),
          ],
          const SizedBox(height: 16),
          Text('Sinopsis', style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(synopsis.isEmpty ? 'Sinopsis belum tersedia.' : synopsis),
        ],
      ),
    );
  }
}
