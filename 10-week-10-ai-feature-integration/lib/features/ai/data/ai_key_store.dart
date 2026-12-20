import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AiKeyStore {
  const AiKeyStore() : _storage = const FlutterSecureStorage();

  static const _apiKeyName = 'gemini_api_key';

  final FlutterSecureStorage _storage;

  Future<String?> readApiKey() => _storage.read(key: _apiKeyName);

  Future<void> saveApiKey(String value) async {
    final apiKey = value.trim();
    if (apiKey.isEmpty) {
      throw ArgumentError('API key tidak boleh kosong.');
    }
    if (apiKey.length > 512) {
      throw ArgumentError('API key tidak valid.');
    }
    await _storage.write(key: _apiKeyName, value: apiKey);
  }

  Future<void> deleteApiKey() => _storage.delete(key: _apiKeyName);
}
