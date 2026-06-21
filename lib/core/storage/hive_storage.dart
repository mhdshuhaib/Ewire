import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/app_constants.dart';

/// Manages Hive local database — opening/closing boxes.
class HiveStorage {
  HiveStorage._();
  static final HiveStorage _instance = HiveStorage._();
  factory HiveStorage() => _instance;

  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static const String _encryptionKeyName = 'hive_encryption_key';

  /// Initializes Hive and opens all required boxes.
  static Future<void> init() async {
    await Hive.initFlutter();
    // Register adapters here when Hive models are added.
    final cipher = HiveAesCipher(await _getEncryptionKey());

    await _openEncryptedBox(AppConstants.cartBoxName, cipher);
    await _openEncryptedBox(AppConstants.wishlistBoxName, cipher);
    await _openEncryptedBox(AppConstants.addressBoxName, cipher);
    await _openEncryptedBox(AppConstants.ordersBoxName, cipher);
  }

  /// Returns the cart box.
  Box get cartBox => Hive.box(AppConstants.cartBoxName);

  /// Returns the wishlist box.
  Box get wishlistBox => Hive.box(AppConstants.wishlistBoxName);

  /// Returns the address box.
  Box get addressBox => Hive.box(AppConstants.addressBoxName);

  /// Returns the orders box.
  Box get ordersBox => Hive.box(AppConstants.ordersBoxName);

  static Future<List<int>> _getEncryptionKey() async {
    final storedKey = await _secureStorage.read(key: _encryptionKeyName);
    if (storedKey != null && storedKey.isNotEmpty) {
      return base64Url.decode(storedKey);
    }

    final key = Hive.generateSecureKey();
    await _secureStorage.write(
      key: _encryptionKeyName,
      value: base64UrlEncode(key),
    );
    return key;
  }

  static Future<void> _openEncryptedBox(
    String boxName,
    HiveCipher cipher,
  ) async {
    try {
      await Hive.openBox(boxName, encryptionCipher: cipher);
    } catch (_) {
      await _migrateUnencryptedBox(boxName, cipher);
    }
  }

  static Future<void> _migrateUnencryptedBox(
    String boxName,
    HiveCipher cipher,
  ) async {
    final oldBox = await Hive.openBox(boxName);
    final entries = <dynamic, dynamic>{
      for (final key in oldBox.keys) key: oldBox.get(key),
    };

    await oldBox.close();
    await Hive.deleteBoxFromDisk(boxName);

    final encryptedBox = await Hive.openBox(boxName, encryptionCipher: cipher);
    if (entries.isNotEmpty) {
      await encryptedBox.putAll(entries);
    }
  }
}
