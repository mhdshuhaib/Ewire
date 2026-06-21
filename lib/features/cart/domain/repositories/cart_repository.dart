import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../entities/cart_item.dart';
import '../../../products/domain/entities/product.dart';

/// Contract for all cart storage operations.
abstract class CartRepository {
  /// Returns all items currently in the cart.
  Future<Either<Failure, List<CartItem>>> getCartItems();

  /// Adds [product] to the cart, incrementing quantity if already present.
  Future<Either<Failure, void>> addToCart(Product product);

  /// Removes the cart item with [productId] entirely.
  Future<Either<Failure, void>> removeFromCart(int productId);

  /// Sets the quantity for [productId] to [quantity]. Removes if quantity ≤ 0.
  Future<Either<Failure, void>> updateQuantity(int productId, int quantity);

  /// Clears all cart items.
  Future<Either<Failure, void>> clearCart();
}
