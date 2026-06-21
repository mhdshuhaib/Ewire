import '../../domain/entities/product.dart';

/// Data model that extends the domain [Product] entity and adds JSON
/// serialization/deserialization. Lives only in the data layer.
class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.title,
    required super.price,
    required super.description,
    required super.category,
    required super.imageUrl,
    required super.ratingRate,
    required super.ratingCount,
  });

  /// Creates a [ProductModel] from a raw JSON map.
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rating = json['rating'] as Map<String, dynamic>? ?? {};
    return ProductModel(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      imageUrl: json['image'] as String? ?? '',
      ratingRate: (rating['rate'] as num?)?.toDouble() ?? 0.0,
      ratingCount: (rating['count'] as num?)?.toInt() ?? 0,
    );
  }

  /// Converts the model back to a JSON map (useful for caching).
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'price': price,
        'description': description,
        'category': category,
        'image': imageUrl,
        'rating': {
          'rate': ratingRate,
          'count': ratingCount,
        },
      };

  /// Converts this model into the domain [Product] entity.
  Product toEntity() => Product(
        id: id,
        title: title,
        price: price,
        description: description,
        category: category,
        imageUrl: imageUrl,
        ratingRate: ratingRate,
        ratingCount: ratingCount,
      );
}
