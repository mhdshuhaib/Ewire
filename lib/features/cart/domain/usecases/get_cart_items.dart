import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/cart_item.dart';
import '../repositories/cart_repository.dart';

/// Use case: Retrieve all current cart items.
class GetCartItems implements UseCase<List<CartItem>, NoParams> {
  final CartRepository repository;
  const GetCartItems(this.repository);

  @override
  Future<Either<Failure, List<CartItem>>> call(NoParams params) =>
      repository.getCartItems();
}
