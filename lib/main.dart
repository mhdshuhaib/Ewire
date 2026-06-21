import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';

import 'features/auth/presentation/widgets/global_auth_listener.dart';

import 'core/storage/hive_storage.dart';
import 'core/theme/app_theme.dart';
import 'core/routes/app_routes.dart';
import 'firebase_options.dart';
import 'features/cart/presentation/providers/cart_provider.dart';
import 'features/products/presentation/providers/product_provider.dart';
import 'features/products/presentation/providers/wishlist_provider.dart';
import 'features/profile/presentation/providers/address_provider.dart';
import 'features/profile/presentation/providers/order_provider.dart';
import 'features/settings/presentation/providers/theme_provider.dart';
import 'shared/providers/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await GoogleSignIn.instance.initialize(
    serverClientId:
        '41739570834-e5pn1rfk48c2nkegdjaakj9m9fi536nh.apps.googleusercontent.com',
  );

  // Initialize local storage.
  await HiveStorage.init();

  // Wire up all dependencies via GetIt.
  await initDependencies();

  runApp(const LuxeShopApp());
}

/// Root application widget. Sets up all [ChangeNotifierProvider]s and
/// applies light/dark theming driven by [ThemeProvider].
class LuxeShopApp extends StatelessWidget {
  const LuxeShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => sl<ThemeProvider>(),
        ),
        ChangeNotifierProvider<ProductProvider>(
          create: (_) => sl<ProductProvider>(),
        ),
        ChangeNotifierProvider<CartProvider>(
          create: (_) => sl<CartProvider>()..loadCart(),
        ),
        ChangeNotifierProvider<WishlistProvider>(
          create: (_) => sl<WishlistProvider>()..loadWishlist(),
        ),
        ChangeNotifierProvider<AddressProvider>(
          create: (_) => sl<AddressProvider>()..loadAddresses(),
        ),
        ChangeNotifierProvider<OrderProvider>(
          create: (_) => sl<OrderProvider>()..loadOrders(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return ScreenUtilInit(
            // Design reference size: iPhone 14 (390×844 logical pixels)
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (context, child) {
              return GlobalAuthListener(
                child: MaterialApp(
                  title: 'Luxe Shop',
                  navigatorKey: AppRoutes.navigatorKey,
                  debugShowCheckedModeBanner: false,
                  theme: AppTheme.light,
                  darkTheme: AppTheme.dark,
                  themeMode: themeProvider.themeMode,
                  initialRoute: AppRoutes.splash,
                  routes: AppRoutes.routes,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
