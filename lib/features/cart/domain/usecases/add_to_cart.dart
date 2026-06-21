import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../../../products/domain/entities/product.dart';
import '../repositories/cart_repository.dart';

/// Use case: Add a product to the cart.
class AddToCart implements UseCase<void, Product> {
  final CartRepository repository;
  const AddToCart(this.repository);

  @override
  Future<Either<Failure, void>> call(Product product) =>
      repository.addToCart(product);
}
