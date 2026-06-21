import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Thin wrapper around secure OS key-value storage for typed reads and writes.
class PreferencesStorage {
  final FlutterSecureStorage _storage;

  const PreferencesStorage(this._storage);

  // ── Primitive helpers ──────────────────────────────────────────────────────

  Future<void> setBool(String key, bool value) {
    return _storage.write(key: key, value: value.toString());
  }

  Future<bool?> getBool(String key) async {
    final value = await _storage.read(key: key);
    if (value == null) return null;
    return value.toLowerCase() == 'true';
  }

  Future<void> setString(String key, String value) {
    return _storage.write(key: key, value: value);
  }

  Future<String?> getString(String key) {
    return _storage.read(key: key);
  }

  Future<void> setInt(String key, int value) {
    return _storage.write(key: key, value: value.toString());
  }

  Future<int?> getInt(String key) async {
    final value = await _storage.read(key: key);
    if (value == null) return null;
    return int.tryParse(value);
  }

  Future<void> remove(String key) {
    return _storage.delete(key: key);
  }

  Future<void> clear() {
    return _storage.deleteAll();
  }
}
