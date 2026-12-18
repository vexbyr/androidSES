import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import 'load_state.dart';

class ProductProvider extends ChangeNotifier {
  ProductProvider(this._api);

  final ApiService _api;

  LoadState _state = LoadState.idle;
  List<Product> _products = [];
  String _error = '';
  int _visibleCount = _pageSize;
  Map<String, String> _categories = {};
  String _query = '';
  String? _selectedCategory;

  /// Сколько товаров показываем за раз; остальные подгружаются при прокрутке.
  static const int _pageSize = 10;

  LoadState get state => _state;
  List<Product> get products => _products;
  String get error => _error;

  /// Последняя ошибка — отсутствие сети (для иконки Wi-Fi на экране ошибки).
  bool get isOffline => _offline;
  bool _offline = false;

  /// slug -> название категории.
  Map<String, String> get categories => _categories;
  String get query => _query;
  String? get selectedCategory => _selectedCategory;

  /// Загруженный список после фильтра по категории и поиска.
  /// Firebase не умеет full-text, поэтому ищем по title/description на клиенте.
  List<Product> get filteredProducts {
    final q = _query.trim().toLowerCase();
    return _products.where((p) {
      if (_selectedCategory != null && p.category != _selectedCategory) {
        return false;
      }
      if (q.isEmpty) return true;
      return p.title.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q);
    }).toList();
  }

  /// «Хиты»: товары в наличии с самым высоким рейтингом.
  List<Product> get hits {
    final list = _products.where((p) => p.inStock).toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));
    return list.take(8).toList();
  }

  /// Часть отфильтрованного списка, которая сейчас показана на экране.
  List<Product> get visibleProducts =>
      filteredProducts.take(_visibleCount).toList();
  bool get hasMore => _visibleCount < filteredProducts.length;

  void setQuery(String value) {
    if (value == _query) return;
    _query = value;
    _visibleCount = _pageSize;
    notifyListeners();
  }

  void selectCategory(String? slug) {
    if (slug == _selectedCategory) return;
    _selectedCategory = slug;
    _visibleCount = _pageSize;
    notifyListeners();
  }

  void loadMore() {
    if (!hasMore) return;
    _visibleCount += _pageSize;
    notifyListeners();
  }

  /// Первая загрузка и «Повторить». [silent] не показывает спиннер (для pull-to-refresh).
  Future<void> loadProducts({bool silent = false}) async {
    if (!silent) {
      _state = LoadState.loading;
      notifyListeners();
    }
    try {
      _products = await _api.fetchProducts();
      _visibleCount = _pageSize;
      await _loadCategories();
      _error = '';
      _offline = false;
      _state = LoadState.success;
    } on ApiException catch (e) {
      _error = e.message;
      _offline = e.offline;
      // При тихом обновлении оставляем старый список, если он уже есть.
      _state = silent && _products.isNotEmpty
          ? LoadState.success
          : LoadState.error;
    } catch (_) {
      _error = 'Что-то пошло не так. Попробуйте ещё раз.';
      _offline = false;
      _state = LoadState.error;
    }
    notifyListeners();
  }

  /// Категории нужны только для чипов: если не загрузились, берём slug из товаров.
  Future<void> _loadCategories() async {
    try {
      _categories = await _api.fetchCategories();
    } catch (_) {
      _categories = {};
    }
    if (_categories.isEmpty) {
      _categories = {for (final p in _products) p.category: p.category};
    }
  }

  /// Товар из уже загруженного списка или null (без сетевого запроса).
  Product? cachedProduct(String id) {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Товар по id: сначала ищем в загруженном списке, иначе спрашиваем сервер.
  Future<Product?> findProduct(String id) async {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return _api.fetchProduct(id);
  }
}
