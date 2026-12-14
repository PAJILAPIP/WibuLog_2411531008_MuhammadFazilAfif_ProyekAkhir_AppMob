import 'package:flutter/material.dart';

import '../models/anime.dart';

class AnimePoster extends StatelessWidget {
  const AnimePoster({super.key, required this.anime});

  final Anime anime;

  @override
  Widget build(BuildContext context) {
    const placeholder = Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        semanticLabel: 'Poster tidak tersedia',
      ),
    );

    final url = anime.imageUrl;
    return Hero(
      tag: 'anime-poster-${anime.id}',
      child: url == null || url.isEmpty
          ? placeholder
          : Image.network(
              url,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(child: CircularProgressIndicator());
              },
              errorBuilder: (context, error, stackTrace) => placeholder,
            ),
    );
  }
}
