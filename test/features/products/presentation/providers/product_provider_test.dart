import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luxeshop/core/utils/failures.dart';
import 'package:luxeshop/features/products/domain/entities/product.dart';
import 'package:luxeshop/features/products/domain/repositories/product_repository.dart';
import 'package:luxeshop/features/products/domain/usecases/get_product_details.dart';
import 'package:luxeshop/features/products/domain/usecases/get_products.dart';
import 'package:luxeshop/features/products/presentation/providers/product_provider.dart';

class _FakeProductRepository implements ProductRepository {
  final List<Product> products;

  const _FakeProductRepository(this.products);

  @override
  Future<Either<Failure, List<Product>>> getProducts() async {
    return Right(products);
  }

  @override
  Future<Either<Failure, Product>> getProductById(int id) async {
    return Right(products.firstWhere((product) => product.id == id));
  }

  @override
  Future<Either<Failure, List<Product>>> getProductsByCategory(
    String category,
  ) async {
    return Right(
      products.where((product) => product.category == category).toList(),
    );
  }

  @override
  Future<Either<Failure, List<String>>> getCategories() async {
    final seen = <String>{};
    return Right(
      products.map((product) => product.category).where(seen.add).toList(),
    );
  }
}

void main() {
  const products = [
    Product(
      id: 1,
      title: 'Leather Backpack',
      price: 89.99,
      description: 'Daily carry bag',
      category: "men's clothing",
      imageUrl: 'https://example.com/backpack.png',
      ratingRate: 4.5,
      ratingCount: 20,
    ),
    Product(
      id: 2,
      title: 'Gold Ring',
      price: 120,
      description: 'Minimal jewelry piece',
      category: 'jewelery',
      imageUrl: 'https://example.com/ring.png',
      ratingRate: 4.8,
      ratingCount: 12,
    ),
    Product(
      id: 3,
      title: 'Wireless Headphones',
      price: 59.5,
      description: 'Audio electronics',
      category: 'electronics',
      imageUrl: 'https://example.com/headphones.png',
      ratingRate: 4.2,
      ratingCount: 42,
    ),
  ];

  ProductProvider buildProvider() {
    const repository = _FakeProductRepository(products);
    return ProductProvider(
      GetProducts(repository),
      GetProductDetails(repository),
    );
  }

  test('search stays scoped to the selected category', () async {
    final provider = buildProvider();
    await provider.fetchProducts();

    provider.filterByCategory('electronics');
    provider.search('leather');

    expect(provider.products, isEmpty);

    provider.search('audio');

    expect(provider.products, isEmpty);

    provider.search('wireless');

    expect(provider.products.map((product) => product.id), [3]);
  });

  test('changing category reapplies the active search query', () async {
    final provider = buildProvider();
    await provider.fetchProducts();

    provider.search('gold');
    expect(provider.products.map((product) => product.id), [2]);

    provider.filterByCategory('electronics');
    expect(provider.products, isEmpty);

    provider.filterByCategory('jewelery');
    expect(provider.products.map((product) => product.id), [2]);
  });

  test('search also matches category names', () async {
    final provider = buildProvider();
    await provider.fetchProducts();

    provider.search('electronics');

    expect(provider.products.map((product) => product.id), [3]);
  });
}
