import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:luxeshop/features/cart/presentation/pages/checkout_success_page.dart';
import 'package:luxeshop/features/settings/presentation/providers/theme_provider.dart';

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
  late FakeThemeProvider fakeThemeProvider;

  setUp(() {
    fakeThemeProvider = FakeThemeProvider();
  });

  Future<void> pumpCheckoutSuccessPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>.value(value: fakeThemeProvider),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (context, child) {
            return const MaterialApp(
              home: CheckoutSuccessPage(),
            );
          },
        ),
      ),
    );
  }

  testWidgets('renders CheckoutSuccessPage with custom success card and animation state', (tester) async {
    await pumpCheckoutSuccessPage(tester);

    // Initial checkmark animation is triggered
    await tester.pump(const Duration(milliseconds: 1050));
    // Verify scale is completed and success title shows up
    expect(find.text('Order Confirmed!'), findsOneWidget);
    expect(find.text('Your order has been placed successfully. Thank you for shopping with us!'), findsOneWidget);

    // Card slide animations
    await tester.pumpAndSettle();

    // Verify card contents
    expect(find.text('Order ID'), findsOneWidget);
    expect(find.textContaining('LS-2026-'), findsOneWidget);
    expect(find.text('Estimated Delivery'), findsOneWidget);
    expect(find.text('3-5 Business Days'), findsOneWidget);
    expect(find.text('Delivery Method'), findsOneWidget);
    expect(find.text('Standard Home Delivery'), findsOneWidget);

    // Verify Continue Shopping Button
    expect(find.text('Continue Shopping'), findsOneWidget);
  });
}
