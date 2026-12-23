import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// El token de la sesión vive en el almacén seguro del sistema
/// (Keychain en iOS, Keystore en Android), nunca en preferencias normales.
class TokenStorage {
  TokenStorage([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _key = 'jornia_token';

  Future<String?> read() => _storage.read(key: _key);

  Future<void> write(String token) => _storage.write(key: _key, value: token);

  Future<void> clear() => _storage.delete(key: _key);
}
