import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../../core/storage/hive_storage.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/product.dart';
import '../../data/models/product_model.dart';

/// Manages wishlist state — loaded and persisted using Hive.
class WishlistProvider extends ChangeNotifier {
  final HiveStorage _storage;

  WishlistProvider(this._storage);

  List<Product> _items = [];
  bool _isLoading = false;

  List<Product> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  bool get isEmpty => _items.isEmpty;

  /// Loads the persisted wishlist items from Hive.
  Future<void> loadWishlist() async {
    _isLoading = true;
    notifyListeners();

    try {
      final rawJson = _storage.wishlistBox.get(AppConstants.wishlistKey) as String?;
      if (rawJson != null && rawJson.isNotEmpty) {
        final list = jsonDecode(rawJson) as List<dynamic>;
        _items = list
            .map((e) => ProductModel.fromJson(e as Map<String, dynamic>).toEntity())
            .toList();
      } else {
        _items = [];
      }
    } catch (e) {
      debugPrint('Error loading wishlist from Hive: $e');
      _items = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Checks if a product is in the wishlist.
  bool isFavorited(int productId) {
    return _items.any((item) => item.id == productId);
  }

  /// Toggles a product's presence in the wishlist and persists the change.
  Future<void> toggleWishlist(Product product) async {
    final exists = isFavorited(product.id);
    if (exists) {
      _items = _items.where((item) => item.id != product.id).toList();
    } else {
      _items = [..._items, product];
    }
    notifyListeners();

    try {
      final jsonList = _items.map((item) {
        return ProductModel(
          id: item.id,
          title: item.title,
          price: item.price,
          description: item.description,
          category: item.category,
          imageUrl: item.imageUrl,
          ratingRate: item.ratingRate,
          ratingCount: item.ratingCount,
        ).toJson();
      }).toList();
      final encoded = jsonEncode(jsonList);
      await _storage.wishlistBox.put(AppConstants.wishlistKey, encoded);
    } catch (e) {
      debugPrint('Error saving wishlist to Hive: $e');
    }
  }

  /// Clears the entire wishlist.
  Future<void> clearWishlist() async {
    _items = [];
    notifyListeners();

    try {
      await _storage.wishlistBox.delete(AppConstants.wishlistKey);
    } catch (e) {
      debugPrint('Error clearing wishlist: $e');
    }
  }
}
