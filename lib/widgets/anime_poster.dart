import 'package:flutter/material.dart';

class AnimePoster extends StatelessWidget {
  const AnimePoster({super.key, required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    const placeholder = Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        semanticLabel: 'Poster tidak tersedia',
      ),
    );

    final url = imageUrl;
    if (url == null || url.isEmpty) return placeholder;

    return Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const Center(child: CircularProgressIndicator());
      },
      errorBuilder: (context, error, stackTrace) => placeholder,
    );
  }
}
