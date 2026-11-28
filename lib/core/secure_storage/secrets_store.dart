import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecretsStore {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const _appPasswordPrefix = 'app_password_';
  static const _liteLlmApiKey = 'litellm_api_key';
  static const _notifyApiToken = 'priority_notify_api_token';

  Future<void> saveAppPassword(String accountKey, String appPassword) async {
    await _storage.write(key: '$_appPasswordPrefix$accountKey', value: appPassword);
  }

  Future<String?> readAppPassword(String accountKey) async {
    return await _storage.read(key: '$_appPasswordPrefix$accountKey');
  }

  Future<void> deleteAppPassword(String accountKey) async {
    await _storage.delete(key: '$_appPasswordPrefix$accountKey');
  }

  Future<void> saveLiteLlmApiKey(String apiKey) async {
    await _storage.write(key: _liteLlmApiKey, value: apiKey);
  }

  Future<String?> readLiteLlmApiKey() async {
    return await _storage.read(key: _liteLlmApiKey);
  }

  Future<void> saveNotifyApiToken(String token) async {
    await _storage.write(key: _notifyApiToken, value: token);
  }

  Future<String?> readNotifyApiToken() async {
    return await _storage.read(key: _notifyApiToken);
  }
}
