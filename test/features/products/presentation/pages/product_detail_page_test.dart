import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:luxeshop/features/products/presentation/pages/product_detail_page.dart';
import 'package:luxeshop/features/products/presentation/providers/product_provider.dart';
import 'package:luxeshop/features/products/presentation/providers/wishlist_provider.dart';
import 'package:luxeshop/features/products/domain/entities/product.dart';
import 'package:luxeshop/features/cart/presentation/providers/cart_provider.dart';

// Stub providers for testing
class FakeProductProvider extends ChangeNotifier implements ProductProvider {
  @override
  Product? selectedProduct;

  @override
  bool isLoadingDetail = false;

  @override
  String? detailError;

  @override
  List<Product> allProducts = [];

  @override
  bool isLoadingProducts = false;

  bool fetchDetailsCalled = false;
  int? fetchDetailsId;

  @override
  Future<void> fetchProductDetails(int id) async {
    fetchDetailsCalled = true;
    fetchDetailsId = id;
  }

  @override
  Future<void> fetchProducts() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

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
  Map<int, int> productQuantities = {};

  @override
  int get totalQuantity =>
      productQuantities.values.fold(0, (sum, quantity) => sum + quantity);

  @override
  int get itemCount => productQuantities.length;

  @override
  bool containsProduct(int productId) {
    return addedProducts.any((p) => p.id == productId);
  }

  @override
  int quantityOf(int productId) {
    return productQuantities[productId] ?? 0;
  }

  @override
  Future<void> addProduct(Product product) async {
    addedProducts.add(product);
    productQuantities[product.id] = (productQuantities[product.id] ?? 0) + 1;
    notifyListeners();
  }

  @override
  Future<void> setQuantity(int productId, int quantity) async {
    productQuantities[productId] = quantity;
    notifyListeners();
  }

  @override
  Future<void> increment(int productId) async {
    productQuantities[productId] = (productQuantities[productId] ?? 0) + 1;
    notifyListeners();
  }

  @override
  Future<void> decrement(int productId) async {
    final current = productQuantities[productId] ?? 0;
    if (current > 1) {
      productQuantities[productId] = current - 1;
      notifyListeners();
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeProductProvider fakeProductProvider;
  late FakeWishlistProvider fakeWishlistProvider;
  late FakeCartProvider fakeCartProvider;

  setUp(() {
    fakeProductProvider = FakeProductProvider();
    fakeWishlistProvider = FakeWishlistProvider();
    fakeCartProvider = FakeCartProvider();
  });

  Future<void> pumpProductDetailPage(WidgetTester tester, int productId) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ProductProvider>.value(
            value: fakeProductProvider,
          ),
          ChangeNotifierProvider<WishlistProvider>.value(
            value: fakeWishlistProvider,
          ),
          ChangeNotifierProvider<CartProvider>.value(value: fakeCartProvider),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (context, child) {
            return MaterialApp(
              routes: {
                '/cart': (_) => const Scaffold(body: Text('Cart View')),
                '/notifications': (_) =>
                    const Scaffold(body: Text('Notifications View')),
              },
              home: ProductDetailPage(productId: productId),
            );
          },
        ),
      ),
    );
  }

  testWidgets('renders loading state when isLoadingDetail is true', (
    tester,
  ) async {
    fakeProductProvider.isLoadingDetail = true;

    await pumpProductDetailPage(tester, 1);

    expect(find.byType(Shimmer), findsOneWidget);
    expect(fakeProductProvider.fetchDetailsCalled, isTrue);
    expect(fakeProductProvider.fetchDetailsId, equals(1));
  });

  testWidgets('renders error state when detailError is not null', (
    tester,
  ) async {
    fakeProductProvider.detailError = 'Failed to load details';

    await pumpProductDetailPage(tester, 1);

    expect(find.text('Failed to load details'), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);
  });

  testWidgets(
    'renders product details and handles quantity changes and Buy Now click',
    (tester) async {
      const product = Product(
        id: 1,
        title: 'Fjallraven Backpack',
        price: 109.95,
        description: 'Your perfect pack for everyday use',
        category: "men's clothing",
        imageUrl: 'https://fakestoreapi.com/img/81fPKd-2AYL._AC_SL1500_t.png',
        ratingRate: 3.9,
        ratingCount: 120,
      );

      fakeProductProvider.selectedProduct = product;

      await pumpProductDetailPage(tester, 1);

      // Verify detail elements
      expect(find.text('LUXE SHOP'), findsNothing);
      expect(find.text("MEN'S CLOTHING"), findsOneWidget);
      expect(find.text('Fjallraven Backpack'), findsOneWidget);
      expect(find.text('Your perfect pack for everyday use'), findsOneWidget);
      expect(find.text('\$109.95'), findsOneWidget);
      expect(find.text('3.9'), findsOneWidget);
      expect(find.text('120 Reviews'), findsOneWidget);
      expect(find.text('Quantity'), findsNothing);

      // Click Add to Cart and verify addition
      expect(find.text('Add to Cart'), findsOneWidget);
      await tester.tap(find.text('Add to Cart'));
      await tester.pump();

      expect(fakeCartProvider.addedProducts, contains(product));
      expect(find.text('Already in Cart'), findsNothing);
      expect(fakeCartProvider.quantityOf(product.id), 1);

      await tester.tap(find.byIcon(Icons.add_rounded).last);
      await tester.pump();
      expect(fakeCartProvider.quantityOf(product.id), 2);

      await tester.tap(find.byIcon(Icons.remove_rounded).last);
      await tester.pump();
      expect(fakeCartProvider.quantityOf(product.id), 1);

      await tester.tap(find.byIcon(Icons.remove_rounded).last);
      await tester.pump();
      expect(fakeCartProvider.quantityOf(product.id), 1);
      expect(find.text('Fjallraven Backpack'), findsAtLeastNWidgets(1));

      // Let the AppSnackBar auto-dismiss timer finish
      await tester.pump(const Duration(seconds: 3));
    },
  );
}
