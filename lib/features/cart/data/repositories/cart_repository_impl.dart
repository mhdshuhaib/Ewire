import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../../../products/data/models/product_model.dart';
import '../../../products/domain/entities/product.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/cart_local_datasource.dart';
import '../models/cart_item_model.dart';

/// Bridges the domain [CartRepository] contract with local Hive storage.
class CartRepositoryImpl implements CartRepository {
  final CartLocalDatasource _local;

  const CartRepositoryImpl(this._local);

  @override
  Future<Either<Failure, List<CartItem>>> getCartItems() async {
    try {
      final models = await _local.getCartItems();
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addToCart(Product product) async {
    try {
      final items = await _local.getCartItems();
      final index = items.indexWhere((i) => i.product.id == product.id);

      if (index >= 0) {
        items[index] = items[index].copyWith(
          quantity: items[index].quantity + 1,
        );
      } else {
        items.add(
          CartItemModel(
            product: ProductModel(
              id: product.id,
              title: product.title,
              price: product.price,
              description: product.description,
              category: product.category,
              imageUrl: product.imageUrl,
              ratingRate: product.ratingRate,
              ratingCount: product.ratingCount,
            ),
            quantity: 1,
          ),
        );
      }

      await _local.saveCartItems(items);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> removeFromCart(int productId) async {
    try {
      final items = await _local.getCartItems();
      items.removeWhere((i) => i.product.id == productId);
      await _local.saveCartItems(items);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateQuantity(
    int productId,
    int quantity,
  ) async {
    try {
      final safeQuantity = quantity < 1 ? 1 : quantity;
      final items = await _local.getCartItems();
      final index = items.indexWhere((i) => i.product.id == productId);

      if (index >= 0) {
        items[index] = items[index].copyWith(quantity: safeQuantity);
        await _local.saveCartItems(items);
      }

      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> clearCart() async {
    try {
      await _local.clearCart();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }
}
