import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';

/// Use case: Retrieve all products from the repository.
class GetProducts implements UseCase<List<Product>, NoParams> {
  final ProductRepository repository;

  const GetProducts(this.repository);

  @override
  Future<Either<Failure, List<Product>>> call(NoParams params) =>
      repository.getProducts();
}
