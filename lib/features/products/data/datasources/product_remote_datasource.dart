import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/failures.dart';
import '../models/product_model.dart';

/// Contract for the remote product data source.
abstract class ProductRemoteDatasource {
  Future<List<ProductModel>> getProducts();
  Future<ProductModel> getProductById(int id);
  Future<List<ProductModel>> getProductsByCategory(String category);
  Future<List<String>> getCategories();
}

/// Dio-based implementation of [ProductRemoteDatasource].
class ProductRemoteDatasourceImpl implements ProductRemoteDatasource {
  final DioClient _dioClient;

  const ProductRemoteDatasourceImpl(this._dioClient);

  @override
  Future<List<ProductModel>> getProducts() async {
    try {
      final response = await _dioClient.dio.get(ApiEndpoints.products);
      final list = response.data as List<dynamic>;
      return list
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw dioExceptionToFailure(e);
    }
  }

  @override
  Future<ProductModel> getProductById(int id) async {
    try {
      final response =
          await _dioClient.dio.get(ApiEndpoints.productById(id));
      return ProductModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw dioExceptionToFailure(e);
    }
  }

  @override
  Future<List<ProductModel>> getProductsByCategory(String category) async {
    try {
      final response = await _dioClient.dio
          .get(ApiEndpoints.productsByCategory(category));
      final list = response.data as List<dynamic>;
      return list
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw dioExceptionToFailure(e);
    }
  }

  @override
  Future<List<String>> getCategories() async {
    try {
      final response = await _dioClient.dio.get(ApiEndpoints.categories);
      return (response.data as List<dynamic>)
          .map((e) => e.toString())
          .toList();
    } on DioException catch (e) {
      throw dioExceptionToFailure(e);
    }
  }
}
