import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:luxeshop/features/profile/presentation/pages/profile_page.dart';
import 'package:luxeshop/features/products/presentation/providers/wishlist_provider.dart';
import 'package:luxeshop/features/products/domain/entities/product.dart';
import 'package:luxeshop/features/settings/presentation/providers/theme_provider.dart';

class FakeWishlistProvider extends ChangeNotifier implements WishlistProvider {
  @override
  List<Product> items = [];

  @override
  bool isLoading = false;

  @override
  bool get isEmpty => items.isEmpty;

  @override
  bool isFavorited(int productId) => false;

  @override
  Future<void> toggleWishlist(Product product) async {}

  @override
  Future<void> loadWishlist() async {}

  @override
  Future<void> clearWishlist() async {}
}

class FakeThemeProvider extends ChangeNotifier implements ThemeProvider {
  @override
  ThemeMode themeMode = ThemeMode.light;

  @override
  bool get isDark => themeMode == ThemeMode.dark;

  @override
  bool get isLight => themeMode == ThemeMode.light;

  @override
  bool get isSystem => themeMode == ThemeMode.system;

  @override
  void toggleTheme() {
    themeMode = themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  @override
  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    notifyListeners();
  }
}

void main() {
  late FakeWishlistProvider fakeWishlistProvider;
  late FakeThemeProvider fakeThemeProvider;

  setUp(() {
    fakeWishlistProvider = FakeWishlistProvider();
    fakeThemeProvider = FakeThemeProvider();
  });

  Future<void> pumpProfilePage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<WishlistProvider>.value(value: fakeWishlistProvider),
          ChangeNotifierProvider<ThemeProvider>.value(value: fakeThemeProvider),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (context, child) {
            return const MaterialApp(
              home: ProfilePage(),
            );
          },
        ),
      ),
    );
  }

  testWidgets('renders all profile screen elements in Light Mode', (tester) async {
    fakeWishlistProvider.items = [];
    fakeThemeProvider.themeMode = ThemeMode.light;

    await pumpProfilePage(tester);

    // Verify app name is NOT present on profile page
    expect(find.text('LUXE SHOP'), findsNothing);

    // Verify User Info
    expect(find.text('Alex Smith'), findsOneWidget);
    expect(find.text('alex.smith@luxemail.com'), findsOneWidget);

    // Verify Stats Bento is removed
    expect(find.text('Orders'), findsNothing);
    expect(find.text('Wishlist'), findsNothing);
    expect(find.text('Rating'), findsNothing);

    // Verify Section Headers
    expect(find.text('ACCOUNT & DETAILS'), findsOneWidget);
    expect(find.text('PREFERENCES'), findsOneWidget);
    expect(find.text('SUPPORT & LEGAL'), findsOneWidget);

    // Verify Menu List Items
    expect(find.text('My Orders'), findsOneWidget);
    expect(find.text('Saved Addresses'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Dark Mode'), findsOneWidget);
    expect(find.text('Help Center'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('About Luxe Shop'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);

    // Verify removed items are NOT present
    expect(find.text('Settings'), findsNothing);
    expect(find.text('Payment Methods'), findsNothing);

    // Verify Version Info
    expect(find.text('Luxe Shop v2.4.0'), findsOneWidget);
  });

  testWidgets('renders profile screen in Dark Mode and checks elements', (tester) async {
    fakeThemeProvider.themeMode = ThemeMode.dark;

    await pumpProfilePage(tester);

    // Verify Wishlist and Dark Mode
    expect(find.text('Wishlist'), findsNothing);
    expect(find.text('Dark Mode'), findsOneWidget);
  });
}
