import 'package:flutter/material.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/products/presentation/pages/home_page.dart';
import '../../features/products/presentation/pages/product_detail_page.dart';
import '../../features/cart/presentation/pages/cart_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/profile/presentation/pages/info_page.dart';
import '../../features/profile/presentation/pages/saved_addresses_page.dart';
import '../../features/profile/presentation/pages/add_address_page.dart';
import '../../features/profile/presentation/pages/my_orders_page.dart';
import '../../features/profile/presentation/pages/help_center_page.dart';
import '../../features/cart/presentation/pages/checkout_processing_page.dart';
import '../../features/cart/presentation/pages/checkout_success_page.dart';
import '../../features/profile/data/models/address_model.dart';

/// Named route definitions for the entire application.
class AppRoutes {
  AppRoutes._();

  /// Global Navigator Key for showing dialogs/snackbars from outside widget tree.
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  // Route Names
  static const String splash = '/';
  static const String home = '/home';
  static const String productDetail = '/product-detail';
  static const String cart = '/cart';
  static const String settings = '/settings';
  static const String login = '/login';
  static const String signUp = '/signup';
  static const String notifications = '/notifications';
  static const String privacyPolicy = '/privacy-policy';
  static const String about = '/about';
  static const String savedAddresses = '/saved-addresses';
  static const String addAddress = '/add-address';
  static const String myOrders = '/my-orders';
  static const String helpCenter = '/help-center';
  static const String checkoutProcessing = '/checkout-processing';
  static const String checkoutSuccess = '/checkout-success';

  /// Returns the complete [RouteSettings] argument typed as [T].
  static T? getArgs<T>(BuildContext context) =>
      ModalRoute.of(context)?.settings.arguments as T?;

  /// Generates all named routes.
  static Map<String, WidgetBuilder> get routes => {
    splash: (_) => const SplashPage(),
    login: (_) => const LoginPage(),
    signUp: (_) => const SignUpPage(),
    home: (_) => const HomePage(),
    productDetail: (context) {
      final id = getArgs<int>(context) ?? 0;
      return ProductDetailPage(productId: id);
    },
    cart: (_) => const CartPage(),
    settings: (_) => const ProfilePage(),
    myOrders: (_) => const MyOrdersPage(),
    savedAddresses: (_) => const SavedAddressesPage(),
    helpCenter: (_) => const HelpCenterPage(),
    checkoutProcessing: (_) => const CheckoutProcessingPage(),
    checkoutSuccess: (_) => const CheckoutSuccessPage(),
    addAddress: (context) {
      final address = getArgs<AddressModel>(context);
      return AddAddressPage(existingAddress: address);
    },
    notifications: (_) => const NotificationsPage(),
    privacyPolicy: (_) => const InfoPage(
      title: 'Privacy Policy',
      sections: [
        InfoSection(
          heading: '1. Introduction',
          body:
              'Welcome to Luxe Shop. We value your privacy and are committed to protecting your personal data. This privacy policy explains how we collect, use, and protect your information.',
          icon: Icons.info_outline_rounded,
        ),
        InfoSection(
          heading: '2. Data We Collect',
          body:
              'We collect information you provide directly to us, such as your name, email address, shipping address, payment information, and search history to process your orders and personalize your experience.',
          icon: Icons.storage_rounded,
        ),
        InfoSection(
          heading: '3. How We Use Data',
          body:
              'Your data is used to process transactions, deliver products, communicate with you about orders, prevent fraud, and improve our services and recommendation algorithms.',
          icon: Icons.bar_chart_rounded,
        ),
        InfoSection(
          heading: '4. Data Protection',
          body:
              'We implement top-tier encryption and security mechanisms to secure your data and protect it against unauthorized access, loss, alteration, or disclosure.',
          icon: Icons.shield_rounded,
        ),
      ],
    ),
    about: (_) => const InfoPage(
      title: 'About Luxe Shop',
      sections: [
        InfoSection(
          heading: 'Our Vision',
          body:
              'Luxe Shop is a premium, modern e-commerce destination curated for users seeking high-quality fashion, jewelry, and electronics. Our platform represents state-of-the-art designs and smooth fluid micro-interactions.',
          icon: Icons.remove_red_eye_outlined,
        ),
        InfoSection(
          heading: 'Premium Standards',
          body:
              'We partner directly with top brands and verify every item through a strict quality authentication pipeline so that your shopping experience is always authentic and elite.',
          icon: Icons.verified_outlined,
        ),
        InfoSection(
          heading: 'Secure Shopping',
          body:
              'Our architecture is built on top-tier security standards, offering fully protected transactions, encrypted client-side preferences, and seamless cloud integration.',
          icon: Icons.lock_outline_rounded,
        ),
        InfoSection(
          heading: 'Contact Us',
          body:
              'Have questions or feedback? Reach out to our dedicated 24/7 concierge desk at support@luxeshop.com.',
          icon: Icons.mail_outline_rounded,
        ),
      ],
    ),
  };
}
