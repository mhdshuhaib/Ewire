import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../repositories/cart_repository.dart';

/// Parameters for removing a cart item.
class RemoveFromCartParams {
  final int productId;
  const RemoveFromCartParams({required this.productId});
}

/// Use case: Remove a product from the cart by ID.
class RemoveFromCart implements UseCase<void, RemoveFromCartParams> {
  final CartRepository repository;
  const RemoveFromCart(this.repository);

  @override
  Future<Either<Failure, void>> call(RemoveFromCartParams params) =>
      repository.removeFromCart(params.productId);
}
