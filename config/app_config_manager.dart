class AppConfigManager {
  final String dbPath;
  final Map<String, String> _storage = {};

  AppConfigManager({required this.dbPath});

  void init() {
    // For now we use in-memory storage as a stub.
    _storage.clear();
  }

  void close() {
    // No-op for stub
  }

  void setTheme(String theme) {
    _storage['theme'] = theme;
  }

  String? getTheme() {
    return _storage['theme'];
  }

  void setApiKey(String provider, String key) {
    _storage['apikey:$provider'] = key;
  }

  String? getApiKey(String provider) {
    return _storage['apikey:$provider'];
  }
}
