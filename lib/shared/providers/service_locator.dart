import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import 'package:luxeshop/core/network/dio_client.dart';
import 'package:luxeshop/core/storage/preferences_storage.dart';
import 'package:luxeshop/core/storage/hive_storage.dart';

// Products
import 'package:luxeshop/features/products/data/datasources/product_remote_datasource.dart';
import 'package:luxeshop/features/products/data/repositories/product_repository_impl.dart';
import 'package:luxeshop/features/products/domain/repositories/product_repository.dart';
import 'package:luxeshop/features/products/domain/usecases/get_products.dart';
import 'package:luxeshop/features/products/domain/usecases/get_product_details.dart';
import 'package:luxeshop/features/products/presentation/providers/product_provider.dart';
import 'package:luxeshop/features/products/presentation/providers/wishlist_provider.dart';
import 'package:luxeshop/features/profile/presentation/providers/address_provider.dart';
import 'package:luxeshop/features/profile/presentation/providers/order_provider.dart';

// Cart
import 'package:luxeshop/features/cart/data/datasources/cart_local_datasource.dart';
import 'package:luxeshop/features/cart/data/repositories/cart_repository_impl.dart';
import 'package:luxeshop/features/cart/domain/repositories/cart_repository.dart';
import 'package:luxeshop/features/cart/domain/usecases/add_to_cart.dart';
import 'package:luxeshop/features/cart/domain/usecases/remove_from_cart.dart';
import 'package:luxeshop/features/cart/domain/usecases/update_cart_quantity.dart';
import 'package:luxeshop/features/cart/domain/usecases/get_cart_items.dart';
import 'package:luxeshop/features/cart/domain/usecases/clear_cart.dart';
import 'package:luxeshop/features/cart/presentation/providers/cart_provider.dart';

// Settings
import 'package:luxeshop/features/settings/presentation/providers/theme_provider.dart';

/// Global service locator instance.
final sl = GetIt.instance;

/// Registers all dependencies. Call once before [runApp].
Future<void> initDependencies() async {
  // ── External ───────────────────────────────────────────────────────────────
  const secureStorage = FlutterSecureStorage();
  sl.registerLazySingleton<FlutterSecureStorage>(() => secureStorage);

  // ── Core ───────────────────────────────────────────────────────────────────
  final dioClient = DioClient();
  dioClient.initialize();
  sl.registerLazySingleton<DioClient>(() => dioClient);
  sl.registerLazySingleton<PreferencesStorage>(
    () => PreferencesStorage(sl<FlutterSecureStorage>()),
  );
  sl.registerLazySingleton<HiveStorage>(() => HiveStorage());

  // ── Products ───────────────────────────────────────────────────────────────
  sl.registerLazySingleton<ProductRemoteDatasource>(
    () => ProductRemoteDatasourceImpl(sl<DioClient>()),
  );
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(sl<ProductRemoteDatasource>()),
  );
  sl.registerLazySingleton<GetProducts>(
    () => GetProducts(sl<ProductRepository>()),
  );
  sl.registerLazySingleton<GetProductDetails>(
    () => GetProductDetails(sl<ProductRepository>()),
  );
  sl.registerFactory<ProductProvider>(
    () => ProductProvider(sl<GetProducts>(), sl<GetProductDetails>()),
  );
  sl.registerFactory<WishlistProvider>(
    () => WishlistProvider(sl<HiveStorage>()),
  );
  sl.registerFactory<AddressProvider>(() => AddressProvider(sl<HiveStorage>()));
  sl.registerFactory<OrderProvider>(() => OrderProvider(sl<HiveStorage>()));

  // ── Cart ───────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<CartLocalDatasource>(
    () => CartLocalDatasourceImpl(sl<HiveStorage>()),
  );
  sl.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(sl<CartLocalDatasource>()),
  );
  sl.registerLazySingleton<AddToCart>(() => AddToCart(sl<CartRepository>()));
  sl.registerLazySingleton<RemoveFromCart>(
    () => RemoveFromCart(sl<CartRepository>()),
  );
  sl.registerLazySingleton<UpdateCartQuantity>(
    () => UpdateCartQuantity(sl<CartRepository>()),
  );
  sl.registerLazySingleton<GetCartItems>(
    () => GetCartItems(sl<CartRepository>()),
  );
  sl.registerLazySingleton<ClearCart>(() => ClearCart(sl<CartRepository>()));
  sl.registerFactory<CartProvider>(
    () => CartProvider(
      addToCart: sl<AddToCart>(),
      removeFromCart: sl<RemoveFromCart>(),
      updateQuantity: sl<UpdateCartQuantity>(),
      getCartItems: sl<GetCartItems>(),
      clearCart: sl<ClearCart>(),
    ),
  );

  // ── Settings ───────────────────────────────────────────────────────────────
  sl.registerFactory<ThemeProvider>(
    () => ThemeProvider(sl<PreferencesStorage>()),
  );
}
