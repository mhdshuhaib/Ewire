import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../../core/storage/hive_storage.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/models/order_model.dart';

/// Manages orders history — loading, saving, and persistence in Hive.
class OrderProvider extends ChangeNotifier {
  final HiveStorage _storage;

  OrderProvider(this._storage);

  List<OrderModel> _orders = [];
  bool _isLoading = false;

  List<OrderModel> get orders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;
  bool get isEmpty => _orders.isEmpty;

  /// Loads the persisted orders from Hive.
  Future<void> loadOrders() async {
    _isLoading = true;
    notifyListeners();

    try {
      final rawJson = _storage.ordersBox.get(AppConstants.ordersKey) as String?;
      if (rawJson != null && rawJson.isNotEmpty) {
        final list = jsonDecode(rawJson) as List<dynamic>;
        _orders = list
            .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        _orders = [];
      }
    } catch (e) {
      debugPrint('Error loading orders from Hive: $e');
      _orders = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Adds a new order to history and persists the change.
  Future<void> addOrder(OrderModel order) async {
    _orders = [order, ..._orders]; // Newest orders first
    notifyListeners();

    try {
      final jsonList = _orders.map((item) => item.toJson()).toList();
      final encoded = jsonEncode(jsonList);
      await _storage.ordersBox.put(AppConstants.ordersKey, encoded);
    } catch (e) {
      debugPrint('Error saving orders to Hive: $e');
    }
  }

  /// Clears the entire orders history.
  Future<void> clearOrders() async {
    _orders = [];
    notifyListeners();

    try {
      await _storage.ordersBox.delete(AppConstants.ordersKey);
    } catch (e) {
      debugPrint('Error clearing orders: $e');
    }
  }
}
