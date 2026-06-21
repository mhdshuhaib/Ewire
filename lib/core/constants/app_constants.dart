/// App-wide constant values used across the application.
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'LuxeShop';
  static const String appVersion = '1.0.0';

  // API
  static const String baseUrl = 'https://fakestoreapi.com';
  static const int connectTimeout = 30000; // milliseconds
  static const int receiveTimeout = 30000;

  // Pagination
  static const int defaultPageSize = 20;
  static const int initialPage = 1;

  // Cache Keys (SecureStorage / Hive)
  static const String themeKey = 'theme_preference';
  static const String cartBoxName = 'cart_box';
  static const String cartKey = 'cart_items';
  static const String wishlistBoxName = 'wishlist_box';
  static const String wishlistKey = 'wishlist_items';
  static const String addressBoxName = 'address_box';
  static const String addressKey = 'saved_addresses';
  static const String ordersBoxName = 'orders_box';
  static const String ordersKey = 'order_history';

  // Asset Paths
  static const String imagesPath = 'assets/images/';
  static const String iconsPath = 'assets/icons/';

  // Durations
  static const Duration splashDuration = Duration(seconds: 2);
  static const Duration animationDuration = Duration(milliseconds: 300);
}
