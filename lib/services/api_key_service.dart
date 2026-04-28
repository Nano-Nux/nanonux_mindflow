import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ApiKeyData {
  final String provider;
  final String apiKey;
  final String? baseUrl;

  ApiKeyData({
    required this.provider,
    required this.apiKey,
    this.baseUrl,
  });

  Map<String, dynamic> toJson() => {
    'provider': provider,
    'apiKey': apiKey,
    if (baseUrl != null) 'baseUrl': baseUrl,
  };

  factory ApiKeyData.fromJson(Map<String, dynamic> json) {
    return ApiKeyData(
      provider: json['provider'] as String,
      apiKey: json['apiKey'] as String,
      baseUrl: json['baseUrl'] as String?,
    );
  }
}

class APIKeyService {
  final FlutterSecureStorage _storage;

  APIKeyService({FlutterSecureStorage? storage}) 
    : _storage = storage ?? const FlutterSecureStorage();

  static const _keysPrefix = 'apikey_';

  Future<void> saveKey(ApiKeyData data) async {
    final value = jsonEncode(data.toJson());
    await _storage.write(key: '$_keysPrefix${data.provider}', value: value);
  }

  Future<ApiKeyData?> getKey(String provider) async {
    final value = await _storage.read(key: '$_keysPrefix$provider');
    if (value == null) return null;
    try {
      final map = jsonDecode(value) as Map<String, dynamic>;
      return ApiKeyData.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> deleteKey(String provider) async {
    await _storage.delete(key: '$_keysPrefix$provider');
  }

  Future<List<ApiKeyData>> listKeys() async {
    final all = await _storage.readAll();
    final keys = <ApiKeyData>[];
    for (final entry in all.entries) {
      if (entry.key.startsWith(_keysPrefix)) {
        try {
          final map = jsonDecode(entry.value) as Map<String, dynamic>;
          keys.add(ApiKeyData.fromJson(map));
        } catch (_) {}
      }
    }
    return keys;
  }
}

final apiKeyServiceProvider = Provider<APIKeyService>((ref) {
  return APIKeyService();
});
