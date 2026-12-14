import 'package:flutter/material.dart';

class AnimePoster extends StatelessWidget {
  const AnimePoster({super.key, required this.imageUrl, this.animeId});

  final String? imageUrl;
  final int? animeId;

  @override
  Widget build(BuildContext context) {
    const placeholder = Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        semanticLabel: 'Poster tidak tersedia',
      ),
    );

    final url = imageUrl;
    final poster = url == null || url.isEmpty
        ? placeholder
        : Image.network(
            url,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const Center(child: CircularProgressIndicator());
            },
            errorBuilder: (context, error, stackTrace) => placeholder,
          );

    if (animeId == null) return poster;
    return Hero(tag: 'anime-poster-$animeId', child: poster);
  }
}
