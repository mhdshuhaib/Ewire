import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../../core/storage/hive_storage.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/models/address_model.dart';

/// Manages saved addresses state — loaded and persisted using Hive.
class AddressProvider extends ChangeNotifier {
  final HiveStorage _storage;

  AddressProvider(this._storage);

  List<AddressModel> _addresses = [];
  bool _isLoading = false;

  List<AddressModel> get addresses => List.unmodifiable(_addresses);
  bool get isLoading => _isLoading;
  bool get isEmpty => _addresses.isEmpty;

  /// Loads the persisted addresses from Hive.
  Future<void> loadAddresses() async {
    _isLoading = true;
    notifyListeners();

    try {
      final rawJson = _storage.addressBox.get(AppConstants.addressKey) as String?;
      if (rawJson != null && rawJson.isNotEmpty) {
        final list = jsonDecode(rawJson) as List<dynamic>;
        _addresses = list
            .map((e) => AddressModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        _addresses = [];
      }
    } catch (e) {
      debugPrint('Error loading addresses from Hive: $e');
      _addresses = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Adds a new address or updates an existing one (if ID matches)
  Future<void> addAddress(AddressModel newAddress) async {
    // If it's the first address, or specifically set as default, handle defaults
    if (_addresses.isEmpty) {
      newAddress = newAddress.copyWith(isDefault: true);
    } else if (newAddress.isDefault) {
      // Unset default from others
      _addresses = _addresses.map((addr) => addr.copyWith(isDefault: false)).toList();
    }

    final existingIndex = _addresses.indexWhere((addr) => addr.id == newAddress.id);
    if (existingIndex >= 0) {
      _addresses[existingIndex] = newAddress;
    } else {
      _addresses.add(newAddress);
    }
    
    await _persistAddresses();
  }

  /// Deletes an address by ID
  Future<void> deleteAddress(String id) async {
    _addresses.removeWhere((addr) => addr.id == id);
    
    // If we deleted the default address, make the first available one default
    if (_addresses.isNotEmpty && !_addresses.any((addr) => addr.isDefault)) {
      _addresses[0] = _addresses[0].copyWith(isDefault: true);
    }

    await _persistAddresses();
  }

  /// Sets a specific address as default
  Future<void> setDefault(String id) async {
    _addresses = _addresses.map((addr) {
      return addr.copyWith(isDefault: addr.id == id);
    }).toList();
    await _persistAddresses();
  }

  /// Persists current memory state to Hive
  Future<void> _persistAddresses() async {
    notifyListeners();
    try {
      final jsonList = _addresses.map((item) => item.toJson()).toList();
      final encoded = jsonEncode(jsonList);
      await _storage.addressBox.put(AppConstants.addressKey, encoded);
    } catch (e) {
      debugPrint('Error saving addresses to Hive: $e');
    }
  }

  /// Clears all addresses (e.g., on logout).
  Future<void> clearAddresses() async {
    _addresses = [];
    notifyListeners();

    try {
      await _storage.addressBox.delete(AppConstants.addressKey);
    } catch (e) {
      debugPrint('Error clearing addresses: $e');
    }
  }
}
