import 'package:flutter_test/flutter_test.dart';
import 'package:wibulog_1008/models/anime.dart';

void main() {
  group('Anime.fromJson', () {
    test('membaca data anime dan mengubah skor bilangan bulat ke double', () {
      final anime = Anime.fromJson({
        'mal_id': 42,
        'title': 'Anime Contoh',
        'images': {
          'jpg': {'image_url': 'https://example.invalid/poster.jpg'},
        },
        'synopsis': 'Sinopsis contoh.',
        'score': 9,
        'episodes': 12,
      });

      expect(anime.id, 42);
      expect(anime.title, 'Anime Contoh');
      expect(anime.imageUrl, 'https://example.invalid/poster.jpg');
      expect(anime.synopsis, 'Sinopsis contoh.');
      expect(anime.score, isA<double>());
      expect(anime.score, 9.0);
      expect(anime.episodes, 12);
    });

    test('menerima anime dengan metadata opsional yang belum tersedia', () {
      final anime = Anime.fromJson({
        'mal_id': 43,
        'title': 'Anime Mendatang',
        'score': null,
        'episodes': null,
      });

      expect(anime.id, 43);
      expect(anime.title, 'Anime Mendatang');
      expect(anime.imageUrl, isNull);
      expect(anime.synopsis, isNull);
      expect(anime.score, isNull);
      expect(anime.episodes, isNull);
    });
  });
}
