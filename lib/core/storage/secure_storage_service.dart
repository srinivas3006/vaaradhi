import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'secure_storage_interface.dart';

class SecureStorageService implements SecureStorageInterface {
  final FlutterSecureStorage _storage;
  SecureStorageService._(this._storage);

  factory SecureStorageService() => SecureStorageService._(
        const FlutterSecureStorage(
          aOptions: AndroidOptions(
            resetOnError: true,
          ),
        ),
      );

  @override
  Future<void> write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (e) {
      if (kDebugMode) debugPrint('SecureStorageService write error for $key: $e');
    }
  }

  @override
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (e) {
      if (kDebugMode) debugPrint('SecureStorageService read error for $key: $e');
      return null;
    }
  }

  @override
  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (e) {
      if (kDebugMode) debugPrint('SecureStorageService delete error for $key: $e');
    }
  }
}
