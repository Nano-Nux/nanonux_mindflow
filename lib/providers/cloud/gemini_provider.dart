import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/ai_model.dart';
import '../../models/model_response.dart';
import '../ai_provider.dart';
import 'cloud_provider_helpers.dart';

class GeminiProvider implements AIProvider {
  @override
  String get id => 'gemini';

  @override
  String get name => 'Google Gemini';

  @override
  Future<List<AiModel>> fetchModels(String apiKey, {String? baseUrl}) async {
    final url = 'https://generativelanguage.googleapis.com/v1beta/models?key=$apiKey';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch Gemini models: ${response.body}');
    }

    final data = jsonDecode(response.body);
    final models = data['models'] as List;

    return models
        .where((m) => (m['name'] as String).contains('gemini'))
        .map((m) {
      final nameStr = m['name'] as String;
      final modelId = nameStr.startsWith('models/') ? nameStr.substring(7) : nameStr;
      return AiModel(
        id: 'gemini-$modelId',
        name: m['displayName'] ?? modelId,
        source: ModelSource.cloud,
        provider: id,
        modelIdentifier: modelId,
      );
    }).toList();
  }

  @override
  Future<ModelResponse> sendMessage(
    List messages,
    AiModel model,
    String apiKey, {
    String? baseUrl,
  }) async {
    final url = 'https://generativelanguage.googleapis.com/v1beta/models/${model.modelIdentifier}:generateContent?key=$apiKey';
    final contents = CloudProviderHelpers.buildGeminiContents(messages.cast());

    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'contents': contents}),
    );

    if (response.statusCode != 200) {
      throw Exception('Gemini Error: ${response.body}');
    }

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    try {
      return ModelResponse.fromRaw(data['candidates'][0]['content']['parts'][0]['text'] as String);
    } catch (_) {
      throw Exception('Could not parse Gemini response: ${response.body}');
    }
  }
}
