import 'package:http/http.dart' as http;

class ConnectionTestResult {
  final bool success;
  final int? latencyMs;
  final String? error;

  ConnectionTestResult({required this.success, this.latencyMs, this.error});
}

class ConnectionTester {
  static Future<ConnectionTestResult> testConnection(String baseUrl, {String? apiKey}) async {
    final watch = Stopwatch()..start();
    
    try {
      final testUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
      
      try {
        final res = await http.get(Uri.parse('$testUrl/api/tags')).timeout(const Duration(seconds: 3));
        if (res.statusCode == 200) {
          watch.stop();
          return ConnectionTestResult(success: true, latencyMs: watch.elapsedMilliseconds);
        }
      } catch (_) {}

      try {
        final effectiveUrl = testUrl.endsWith('/v1') ? testUrl : '$testUrl/v1';
        final headers = apiKey != null && apiKey.isNotEmpty ? {'Authorization': 'Bearer $apiKey'} : <String, String>{};
        final res = await http.get(Uri.parse('$effectiveUrl/models'), headers: headers).timeout(const Duration(seconds: 3));
        if (res.statusCode == 200 || res.statusCode == 401) {
          watch.stop();
          return ConnectionTestResult(
            success: res.statusCode == 200, 
            latencyMs: watch.elapsedMilliseconds,
            error: res.statusCode == 401 ? 'Unauthorized (Invalid API Key)' : null,
          );
        }
      } catch (_) {}

      return ConnectionTestResult(success: false, error: 'Could not connect to or identify API at $baseUrl');
    } catch (e) {
      return ConnectionTestResult(success: false, error: e.toString());
    }
  }
}
