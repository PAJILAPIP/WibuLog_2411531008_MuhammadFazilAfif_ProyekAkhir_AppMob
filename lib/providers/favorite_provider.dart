import 'package:flutter/foundation.dart';

import '../models/anime.dart';

class FavoriteProvider extends ChangeNotifier {
  final Map<int, Anime> _favorites = {};

  List<Anime> get favorites => _favorites.values.toList(growable: false);

  bool isFavorite(int animeId) => _favorites.containsKey(animeId);

  void toggleFavorite(Anime anime) {
    if (isFavorite(anime.id)) {
      _favorites.remove(anime.id);
    } else {
      _favorites[anime.id] = anime;
    }
    notifyListeners();
  }
}
