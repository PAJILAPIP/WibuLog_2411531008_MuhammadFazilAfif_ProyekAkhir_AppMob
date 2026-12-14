import 'package:flutter/foundation.dart';

class FavoriteProvider extends ChangeNotifier {
  final Set<int> _favoriteIds = {};

  bool isFavorite(int animeId) => _favoriteIds.contains(animeId);

  void toggleFavorite(int animeId) {
    if (isFavorite(animeId)) {
      _favoriteIds.remove(animeId);
    } else {
      _favoriteIds.add(animeId);
    }
    notifyListeners();
  }
}
