/// All API endpoint paths — relative to the Dio base URL.
/// Do NOT include the base URL here; Dio prepends it automatically.
class ApiEndpoints {
  ApiEndpoints._();

  // Products
  static const String products = '/products';
  static String productById(int id) => '/products/$id';
  static const String categories = '/products/categories';
  static String productsByCategory(String category) =>
      '/products/category/$category';
}
