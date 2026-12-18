import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';

/// Хранит только id избранных товаров: сами товары берём из каталога.
class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider({StorageService? storage}) : _storage = storage {
    _ids.addAll(storage?.loadFavoriteIds() ?? const []);
  }

  final StorageService? _storage;
  final Set<String> _ids = {};

  Set<String> get ids => Set.unmodifiable(_ids);
  int get count => _ids.length;
  bool isFavorite(String id) => _ids.contains(id);

  void toggle(String id) {
    if (!_ids.remove(id)) _ids.add(id);
    _storage?.saveFavoriteIds(_ids.toList()).catchError((_) {});
    notifyListeners();
  }
}
