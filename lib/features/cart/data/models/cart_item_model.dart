import '../../../products/data/models/product_model.dart';

import '../../domain/entities/cart_item.dart';

/// Data model for [CartItem]. Handles JSON serialization for Hive persistence.
class CartItemModel {
  final ProductModel product;
  final int quantity;

  const CartItemModel({
    required this.product,
    required this.quantity,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      product: ProductModel.fromJson(
          json['product'] as Map<String, dynamic>),
      quantity: json['quantity'] as int,
    );
  }

  Map<String, dynamic> toJson() => {
        'product': product.toJson(),
        'quantity': quantity,
      };

  /// Creates a [CartItemModel] from the domain entity.
  factory CartItemModel.fromEntity(CartItem item) => CartItemModel(
        product: ProductModel(
          id: item.product.id,
          title: item.product.title,
          price: item.product.price,
          description: item.product.description,
          category: item.product.category,
          imageUrl: item.product.imageUrl,
          ratingRate: item.product.ratingRate,
          ratingCount: item.product.ratingCount,
        ),
        quantity: item.quantity,
      );

  /// Converts this model to the domain [CartItem] entity.
  CartItem toEntity() => CartItem(
        product: product.toEntity(),
        quantity: quantity,
      );

  CartItemModel copyWith({int? quantity}) => CartItemModel(
        product: product,
        quantity: quantity ?? this.quantity,
      );
}
