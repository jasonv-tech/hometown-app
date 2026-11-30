import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'secure_storage_service.g.dart';

/// Wraps the OS keychain/keystore for the auth token and other secrets.
class SecureStorageService {
  SecureStorageService([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _kAuthToken = 'auth_token';

  Future<String?> readToken() => _storage.read(key: _kAuthToken);
  Future<void> writeToken(String token) =>
      _storage.write(key: _kAuthToken, value: token);
  Future<void> clearToken() => _storage.delete(key: _kAuthToken);
}

@Riverpod(keepAlive: true)
SecureStorageService secureStorage(Ref ref) => SecureStorageService();
