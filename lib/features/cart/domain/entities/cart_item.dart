import 'package:equatable/equatable.dart';
import '../../../products/domain/entities/product.dart';

/// Domain entity representing one item in the shopping cart.
class CartItem extends Equatable {
  final Product product;
  final int quantity;

  const CartItem({
    required this.product,
    required this.quantity,
  });

  /// Returns a new [CartItem] with an updated [quantity].
  CartItem copyWith({int? quantity}) => CartItem(
        product: product,
        quantity: quantity ?? this.quantity,
      );

  /// Computed total price for this line item.
  double get totalPrice => product.price * quantity;

  @override
  List<Object?> get props => [product.id, quantity];
}
