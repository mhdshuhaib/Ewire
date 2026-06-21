import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../entities/product.dart';

/// Contract defining all product-related data operations.
abstract class ProductRepository {
  /// Fetches the list of all products.
  Future<Either<Failure, List<Product>>> getProducts();

  /// Fetches a single product by [id].
  Future<Either<Failure, Product>> getProductById(int id);

  /// Fetches products filtered by [category].
  Future<Either<Failure, List<Product>>> getProductsByCategory(
      String category);

  /// Fetches all available categories.
  Future<Either<Failure, List<String>>> getCategories();
}
