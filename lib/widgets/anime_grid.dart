import 'package:flutter/material.dart';

import '../models/anime.dart';
import '../pages/anime_detail_page.dart';
import 'anime_card.dart';

class AnimeGrid extends StatelessWidget {
  const AnimeGrid({super.key, required this.anime});

  final List<Anime> anime;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.66,
      ),
      itemCount: anime.length,
      itemBuilder: (context, index) {
        final item = anime[index];
        return AnimeCard(
          anime: item,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AnimeDetailPage(anime: item),
              ),
            );
          },
        );
      },
    );
  }
}
