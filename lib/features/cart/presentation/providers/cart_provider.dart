import 'package:flutter/foundation.dart';
import '../../../../core/utils/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../../../products/domain/entities/product.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/usecases/add_to_cart.dart';
import '../../domain/usecases/get_cart_items.dart';
import '../../domain/usecases/remove_from_cart.dart';
import '../../domain/usecases/update_cart_quantity.dart';
import '../../domain/usecases/clear_cart.dart';

/// Manages cart state — items, totals, loading, and persistence.
class CartProvider extends ChangeNotifier {
  final AddToCart _addToCart;
  final RemoveFromCart _removeFromCart;
  final UpdateCartQuantity _updateQuantity;
  final GetCartItems _getCartItems;
  final ClearCart _clearCart;

  CartProvider({
    required AddToCart addToCart,
    required RemoveFromCart removeFromCart,
    required UpdateCartQuantity updateQuantity,
    required GetCartItems getCartItems,
    required ClearCart clearCart,
  }) : _addToCart = addToCart,
       _removeFromCart = removeFromCart,
       _updateQuantity = updateQuantity,
       _getCartItems = getCartItems,
       _clearCart = clearCart;

  // ── State ──────────────────────────────────────────────────────────────────

  List<CartItem> _items = [];
  bool _isLoading = false;
  String? _error;

  /// Ensures all mutating operations are serialized to avoid Hive
  /// read-modify-write race conditions (e.g. rapid add-to-cart taps).
  Future<void> _pendingOperation = Future.value();

  // ── Getters ────────────────────────────────────────────────────────────────

  List<CartItem> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isEmpty => _items.isEmpty;

  /// Total number of individual units in the cart.
  int get totalQuantity => _items.fold(0, (sum, item) => sum + item.quantity);

  /// Grand total price for all items.
  double get totalPrice =>
      _items.fold(0.0, (sum, item) => sum + item.totalPrice);

  /// Number of distinct products in the cart.
  int get itemCount => _items.length;

  /// Returns the quantity of [productId] in the cart (0 if absent).
  int quantityOf(int productId) {
    try {
      return _items.firstWhere((i) => i.product.id == productId).quantity;
    } catch (_) {
      return 0;
    }
  }

  /// Returns true if [productId] is in the cart.
  bool containsProduct(int productId) =>
      _items.any((i) => i.product.id == productId);

  // ── Actions ────────────────────────────────────────────────────────────────

  /// Loads persisted cart items from local storage.
  Future<void> loadCart() async {
    _setLoading(true);
    final result = await _getCartItems(const NoParams());
    result.fold((f) => _error = _mapFailure(f), (items) => _items = items);
    _setLoading(false);
  }

  /// Adds [product] to the cart and persists the change.
  Future<void> addProduct(Product product) {
    _pendingOperation = _pendingOperation.then((_) async {
      final result = await _addToCart(product);
      result.fold((f) => _error = _mapFailure(f), (_) {
        final index = _items.indexWhere((i) => i.product.id == product.id);
        if (index >= 0) {
          _items[index] = _items[index].copyWith(
            quantity: _items[index].quantity + 1,
          );
        } else {
          _items = [..._items, CartItem(product: product, quantity: 1)];
        }
      });
      notifyListeners();
    });
    return _pendingOperation;
  }

  /// Removes the item for [productId] from the cart.
  Future<void> removeProduct(int productId) {
    _pendingOperation = _pendingOperation.then((_) async {
      final result = await _removeFromCart(
        RemoveFromCartParams(productId: productId),
      );
      result.fold(
        (f) => _error = _mapFailure(f),
        (_) => _items = _items.where((i) => i.product.id != productId).toList(),
      );
      notifyListeners();
    });
    return _pendingOperation;
  }

  /// Sets the quantity for [productId] to [quantity].
  Future<void> setQuantity(int productId, int quantity) {
    final safeQuantity = quantity < 1 ? 1 : quantity;
    _pendingOperation = _pendingOperation.then((_) async {
      final result = await _updateQuantity(
        UpdateCartQuantityParams(productId: productId, quantity: safeQuantity),
      );
      result.fold((f) => _error = _mapFailure(f), (_) {
        final index = _items.indexWhere((i) => i.product.id == productId);
        if (index >= 0) {
          _items[index] = _items[index].copyWith(quantity: safeQuantity);
        }
      });
      notifyListeners();
    });
    return _pendingOperation;
  }

  /// Increments the quantity of [productId] by 1.
  Future<void> increment(int productId) async {
    final current = quantityOf(productId);
    await setQuantity(productId, current + 1);
  }

  /// Decrements the quantity of [productId] by 1, stopping at 1.
  Future<void> decrement(int productId) async {
    final current = quantityOf(productId);
    if (current <= 1) return;
    await setQuantity(productId, current - 1);
  }

  /// Clears all items in the cart and persists the change locally.
  Future<void> clearCart() {
    _pendingOperation = _pendingOperation.then((_) async {
      final result = await _clearCart(const NoParams());
      result.fold(
        (f) => _error = _mapFailure(f),
        (_) => _items = [],
      );
      notifyListeners();
    });
    return _pendingOperation;
  }

  // ── Private ────────────────────────────────────────────────────────────────

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _mapFailure(Failure f) => f.message;
}
