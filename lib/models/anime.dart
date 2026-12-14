class Anime {
  const Anime({
    required this.id,
    required this.title,
    this.imageUrl,
    this.synopsis,
    this.score,
    this.episodes,
  });

  final int id;
  final String title;
  final String? imageUrl;
  final String? synopsis;
  final double? score;
  final int? episodes;

  factory Anime.fromJson(Map<String, dynamic> json) {
    final images = json['images'] as Map<String, dynamic>?;
    final jpg = images?['jpg'] as Map<String, dynamic>?;

    return Anime(
      id: json['mal_id'] as int,
      title: json['title'] as String,
      imageUrl: jpg?['image_url'] as String?,
      synopsis: json['synopsis'] as String?,
      score: (json['score'] as num?)?.toDouble(),
      episodes: json['episodes'] as int?,
    );
  }
}
