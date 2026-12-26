import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

extension SafeStorage on FlutterSecureStorage {
  /// Reads [key], treating an unreadable value as absent.
  ///
  /// Android can lose the Keystore key behind the stored data (a restored
  /// backup, a corrupted Keystore). Every read then throws, and at startup that
  /// would keep the app from opening at all. Writing the key again repairs it.
  Future<String?> readOrNull(String key) async {
    try {
      return await read(key: key);
    } on Exception catch (e) {
      debugPrint('secure storage: $key is unreadable: $e');
      return null;
    }
  }
}
