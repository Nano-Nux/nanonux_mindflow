import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/ai_model.dart';
import '../../models/model_response.dart';
import '../ai_provider.dart';
import 'cloud_provider_helpers.dart';

class OpenRouterProvider implements AIProvider {
  @override
  String get id => 'openrouter';

  @override
  String get name => 'OpenRouter';

  @override
  Future<List<AiModel>> fetchModels(String apiKey, {String? baseUrl}) async {
    final response = await http.get(
      Uri.parse('https://openrouter.ai/api/v1/models'),
      headers: {
        'Authorization': 'Bearer $apiKey',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch OpenRouter models');
    }

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    final models = data['data'] as List;

    return models.map((m) {
      return AiModel(
        id: 'or-${m['id']}',
        name: m['name'] ?? m['id'],
        source: ModelSource.cloud,
        provider: id,
        modelIdentifier: m['id'],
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
     final payloadMessages = CloudProviderHelpers.buildOpenAiCompatibleMessages(messages.cast());

    final response = await http.post(
      Uri.parse('https://openrouter.ai/api/v1/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
        'HTTP-Referer': 'https://nanonux.dev',
        'X-Title': 'MindFlow Platform',
      },
      body: jsonEncode({
        'model': model.modelIdentifier,
        'messages': payloadMessages,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('OpenRouter Error: ${response.body}');
    }

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    return ModelResponse.fromRaw(data['choices'][0]['message']['content'].toString());
  }
}
