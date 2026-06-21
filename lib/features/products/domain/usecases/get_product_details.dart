import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';

/// Parameters for fetching a single product.
class GetProductDetailsParams {
  final int id;
  const GetProductDetailsParams({required this.id});
}

/// Use case: Retrieve a product's details by its ID.
class GetProductDetails implements UseCase<Product, GetProductDetailsParams> {
  final ProductRepository repository;

  const GetProductDetails(this.repository);

  @override
  Future<Either<Failure, Product>> call(GetProductDetailsParams params) =>
      repository.getProductById(params.id);
}
