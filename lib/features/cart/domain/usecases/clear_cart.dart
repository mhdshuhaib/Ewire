import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../repositories/cart_repository.dart';

/// Use case to clear all items from the cart.
class ClearCart implements UseCase<void, NoParams> {
  final CartRepository repository;

  const ClearCart(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) =>
      repository.clearCart();
}
