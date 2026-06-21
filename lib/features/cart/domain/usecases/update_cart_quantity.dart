import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../repositories/cart_repository.dart';

/// Parameters for updating a cart item quantity.
class UpdateCartQuantityParams {
  final int productId;
  final int quantity;
  const UpdateCartQuantityParams({
    required this.productId,
    required this.quantity,
  });
}

/// Use case: Update the quantity of a specific cart item.
class UpdateCartQuantity
    implements UseCase<void, UpdateCartQuantityParams> {
  final CartRepository repository;
  const UpdateCartQuantity(this.repository);

  @override
  Future<Either<Failure, void>> call(UpdateCartQuantityParams params) =>
      repository.updateQuantity(params.productId, params.quantity);
}
