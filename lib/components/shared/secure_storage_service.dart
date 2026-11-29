import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:bolsillohn/components/utils/constantes.dart';

// Los tokens nunca se guardan en preferencias comunes: siempre en el
// almacenamiento seguro del telefono (Keychain / Keystore).
class SecureStorageService {
  static const _storage = FlutterSecureStorage();

  Future<void> saveTokens({required String access, required String refresh}) async {
    await _storage.write(key: storageAccessToken, value: access);
    await _storage.write(key: storageRefreshToken, value: refresh);
  }

  Future<String?> readAccessToken() => _storage.read(key: storageAccessToken);

  Future<String?> readRefreshToken() => _storage.read(key: storageRefreshToken);

  Future<void> clear() async {
    await _storage.delete(key: storageAccessToken);
    await _storage.delete(key: storageRefreshToken);
  }
}
