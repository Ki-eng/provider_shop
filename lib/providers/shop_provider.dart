import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider_shop/data/product_data.dart';
import 'package:provider_shop/models/product.dart';
import 'package:shared_preferences/shared_preferences.dart';

//Single source of truth for the catalog, the cart and the favorites.
//Every mutating method calls [notifyListeners] and saves to SharedPreferences.
class ShopProvider extends ChangeNotifier {
  static const int maxQuantity = 99;
  static const String _cartKey = 'cart_quantities';
  static const String _favoritesKey = 'favorite_ids';

  final List<Product> _products = List.of(catalog);
  final Set<int> _favoriteIds = {};
  String _query = '';
  bool _isLoading = true;

  // Saves are chained so they always finish in the order they were requested.
  Future<void> _saveQueue = Future.value();

  // Read-only state

  bool get isLoading => _isLoading;
  String get searchQuery => _query;
  List<Product> get products => List.unmodifiable(_products);

  /// Products matching the search text (name or category).
  List<Product> get filteredProducts {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return List.of(_products);
    return _products
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.category.toLowerCase().contains(q),
        )
        .toList();
  }

  List<int> get filteredProductIds =>
      filteredProducts.map((p) => p.id).toList();

  /// Products with quantity > 0.
  List<Product> get cartItems => _products.where((p) => p.isInCart).toList();

  List<int> get favoriteProductIds => _products
      .where((p) => _favoriteIds.contains(p.id))
      .map((p) => p.id)
      .toList();

  int get favoritesCount => _favoriteIds.length;

  /// Total number of units in the cart.
  int get totalItems => _products.fold(0, (sum, p) => sum + p.quantity);

  double get totalPrice => _products.fold(0.0, (sum, p) => sum + p.totalPrice);

  bool isFavorite(int id) => _favoriteIds.contains(id);

  Product productById(int id) => _products.firstWhere((p) => p.id == id);

  int quantityOf(int id) => productById(id).quantity;

  /// Completes when every queued save has finished (handy in tests).
  Future<void> get pendingSave => _saveQueue;

  // Cart actions

  void addToCart(int id) => updateQuantity(id, quantityOf(id) + 1);

  void decrementQuantity(int id) => updateQuantity(id, quantityOf(id) - 1);

  void removeFromCart(int id) => updateQuantity(id, 0);

  /// Sets the quantity, clamped to 0..[maxQuantity]. Zero removes the item.
  void updateQuantity(int id, int quantity) {
    final index = _products.indexWhere((p) => p.id == id);
    if (index < 0) return;
    final clamped = quantity.clamp(0, maxQuantity).toInt();
    if (_products[index].quantity == clamped) return;
    _products[index] = _products[index].copyWith(quantity: clamped);
    notifyListeners();
    _persist();
  }

  void clearCart() {
    if (totalItems == 0) return;
    for (var i = 0; i < _products.length; i++) {
      _products[i] = _products[i].copyWith(quantity: 0);
    }
    notifyListeners();
    _persist();
  }

  // Favorites & search

  void toggleFavorite(int id) {
    if (!_favoriteIds.remove(id)) _favoriteIds.add(id);
    notifyListeners();
    _persist();
  }

  void setSearchQuery(String query) {
    if (query == _query) return;
    _query = query;
    notifyListeners();
  }

  // Persistence

  //Restores the cart and favorites saved by a previous run.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final rawCart = prefs.getString(_cartKey);
      if (rawCart != null) {
        final saved = jsonDecode(rawCart) as Map<String, dynamic>;
        for (var i = 0; i < _products.length; i++) {
          final qty = saved['${_products[i].id}'];
          if (qty is int) {
            _products[i] = _products[i].copyWith(
              quantity: qty.clamp(0, maxQuantity).toInt(),
            );
          }
        }
      }

      final rawFavorites = prefs.getStringList(_favoritesKey) ?? const [];
      _favoriteIds
        ..clear()
        ..addAll(rawFavorites.map(int.tryParse).whereType<int>());
    } catch (_) {
      // Corrupt or unavailable storage: start with an empty cart.
    }
    _isLoading = false;
    notifyListeners();
  }

  void _persist() {
    _saveQueue = _saveQueue.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        final cart = {
          for (final p in _products)
            if (p.quantity > 0) '${p.id}': p.quantity,
        };
        await prefs.setString(_cartKey, jsonEncode(cart));
        await prefs.setStringList(
          _favoritesKey,
          _favoriteIds.map((id) => '$id').toList(),
        );
      } catch (_) {
        // Ignore storage errors; in-memory state is still correct.
      }
    });
  }
}
