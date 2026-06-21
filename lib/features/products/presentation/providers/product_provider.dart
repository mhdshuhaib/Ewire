import 'package:flutter/foundation.dart';
import '../../../../core/utils/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_product_details.dart';
import '../../domain/usecases/get_products.dart';

/// Manages product list & product detail state for the UI.
class ProductProvider extends ChangeNotifier {
  final GetProducts _getProducts;
  final GetProductDetails _getProductDetails;

  ProductProvider(this._getProducts, this._getProductDetails);

  // ── State ──────────────────────────────────────────────────────────────────

  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  List<String> _categories = [];
  String _selectedCategory = 'all';
  String _searchQuery = '';
  Product? _selectedProduct;

  bool _isLoadingProducts = false;
  bool _isLoadingDetail = false;
  String? _productsError;
  String? _detailError;

  // ── Getters ────────────────────────────────────────────────────────────────

  List<Product> get products => _filteredProducts;
  List<Product> get allProducts => _products;
  List<String> get categories => ['all', ..._categories];
  String get selectedCategory => _selectedCategory;
  Product? get selectedProduct => _selectedProduct;

  bool get isLoadingProducts => _isLoadingProducts;
  bool get isLoadingDetail => _isLoadingDetail;
  String? get productsError => _productsError;
  String? get detailError => _detailError;

  bool get hasError => _productsError != null;
  bool get hasDetailError => _detailError != null;

  // ── Actions ────────────────────────────────────────────────────────────────

  /// Fetches all products from the API.
  Future<void> fetchProducts() async {
    _setProductsLoading(true);
    _productsError = null;

    final result = await _getProducts(const NoParams());

    result.fold((failure) => _productsError = _mapFailureToMessage(failure), (
      products,
    ) {
      _products = products;
      _applyFilter();
      _extractCategories();
    });

    _setProductsLoading(false);
  }

  /// Fetches a product's details by [id].
  Future<void> fetchProductDetails(int id) async {
    _setDetailLoading(true);
    _detailError = null;
    _selectedProduct = null;

    final result = await _getProductDetails(GetProductDetailsParams(id: id));

    result.fold(
      (failure) => _detailError = _mapFailureToMessage(failure),
      (product) => _selectedProduct = product,
    );

    _setDetailLoading(false);
  }

  /// Filters the displayed product list by [category].
  void filterByCategory(String category) {
    _selectedCategory = category;
    _applyFilter();
    notifyListeners();
  }

  /// Searches products by title or category inside the selected category.
  void search(String query) {
    _searchQuery = query.trim();
    _applyFilter();
    notifyListeners();
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  void _applyFilter() {
    final lowerQuery = _searchQuery.toLowerCase();
    final categoryFiltered = _selectedCategory == 'all'
        ? _products
        : _products.where((p) => p.category == _selectedCategory);

    if (lowerQuery.isEmpty) {
      _filteredProducts = List.from(categoryFiltered);
      return;
    }

    _filteredProducts = categoryFiltered.where((product) {
      return product.title.toLowerCase().contains(lowerQuery) ||
          product.category.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  void _extractCategories() {
    final seen = <String>{};
    _categories = _products.map((p) => p.category).where(seen.add).toList();
  }

  void _setProductsLoading(bool value) {
    _isLoadingProducts = value;
    notifyListeners();
  }

  void _setDetailLoading(bool value) {
    _isLoadingDetail = value;
    notifyListeners();
  }

  String _mapFailureToMessage(Failure failure) => failure.message;
}
