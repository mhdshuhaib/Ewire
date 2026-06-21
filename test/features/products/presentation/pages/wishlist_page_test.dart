import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:luxeshop/features/products/presentation/pages/wishlist_page.dart';
import 'package:luxeshop/features/products/presentation/providers/wishlist_provider.dart';
import 'package:luxeshop/features/products/domain/entities/product.dart';
import 'package:luxeshop/features/cart/presentation/providers/cart_provider.dart';

// Simple stub class to fake WishlistProvider for tests without Hive dependencies.
class FakeWishlistProvider extends ChangeNotifier implements WishlistProvider {
  @override
  List<Product> items = [];

  @override
  bool isLoading = false;

  @override
  bool get isEmpty => items.isEmpty;

  bool toggleCalled = false;
  Product? toggledProduct;

  @override
  bool isFavorited(int productId) {
    return items.any((p) => p.id == productId);
  }

  @override
  Future<void> toggleWishlist(Product product) async {
    toggleCalled = true;
    toggledProduct = product;
    if (isFavorited(product.id)) {
      items.removeWhere((p) => p.id == product.id);
    } else {
      items.add(product);
    }
    notifyListeners();
  }

  @override
  Future<void> loadWishlist() async {}

  @override
  Future<void> clearWishlist() async {}
}

class FakeCartProvider extends ChangeNotifier implements CartProvider {
  List<Product> addedProducts = [];

  @override
  bool containsProduct(int productId) {
    return addedProducts.any((p) => p.id == productId);
  }

  @override
  Future<void> addProduct(Product product) async {
    addedProducts.add(product);
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeWishlistProvider fakeWishlistProvider;
  late FakeCartProvider fakeCartProvider;

  setUp(() {
    fakeWishlistProvider = FakeWishlistProvider();
    fakeCartProvider = FakeCartProvider();
  });

  Future<void> pumpWishlistPage(
    WidgetTester tester, {
    required bool isGridView,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<WishlistProvider>.value(
            value: fakeWishlistProvider,
          ),
          ChangeNotifierProvider<CartProvider>.value(value: fakeCartProvider),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (context, child) {
            return MaterialApp(home: WishlistPage(isGridView: isGridView));
          },
        ),
      ),
    );
  }

  testWidgets('renders empty state when wishlist is empty', (tester) async {
    fakeWishlistProvider.items = [];

    await pumpWishlistPage(tester, isGridView: true);

    expect(find.text('My Wishlist'), findsOneWidget);
    expect(find.text('Your Wishlist is Empty'), findsOneWidget);
    expect(find.text('Start Shopping'), findsNothing);
  });

  testWidgets('renders grid cards when items exist in wishlist', (
    tester,
  ) async {
    const product = Product(
      id: 1,
      title: 'Foldsack No. 1 Backpack',
      price: 109.95,
      description: 'Fits 15 Laptops',
      category: "men's clothing",
      imageUrl: 'https://fakestoreapi.com/img/81fPKd-2AYL._AC_SL1500_t.png',
      ratingRate: 3.9,
      ratingCount: 120,
    );

    fakeWishlistProvider.items = [product];

    await pumpWishlistPage(tester, isGridView: true);

    expect(find.text('My Wishlist'), findsOneWidget);
    expect(find.text('Foldsack No. 1 Backpack'), findsOneWidget);
    expect(find.text('Your Wishlist is Empty'), findsNothing);
  });
}
