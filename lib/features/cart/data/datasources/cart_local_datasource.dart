import 'dart:convert';
import '../../../../core/storage/hive_storage.dart';
import '../../../../core/constants/app_constants.dart';

import '../models/cart_item_model.dart';

/// Contract for the local cart data source.
abstract class CartLocalDatasource {
  Future<List<CartItemModel>> getCartItems();
  Future<void> saveCartItems(List<CartItemModel> items);
  Future<void> clearCart();
}

/// Hive-based implementation of [CartLocalDatasource].
class CartLocalDatasourceImpl implements CartLocalDatasource {
  final HiveStorage _storage;

  const CartLocalDatasourceImpl(this._storage);

  @override
  Future<List<CartItemModel>> getCartItems() async {
    final rawJson =
        _storage.cartBox.get(AppConstants.cartKey) as String?;
    if (rawJson == null || rawJson.isEmpty) return [];

    final list = jsonDecode(rawJson) as List<dynamic>;
    return list
        .map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveCartItems(List<CartItemModel> items) async {
    final encoded = jsonEncode(items.map((i) => i.toJson()).toList());
    await _storage.cartBox.put(AppConstants.cartKey, encoded);
  }

  @override
  Future<void> clearCart() async {
    await _storage.cartBox.delete(AppConstants.cartKey);
  }
}
