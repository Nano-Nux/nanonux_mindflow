import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/ai_model.dart';
import '../../models/model_response.dart';
import '../ai_provider.dart';
import 'cloud_provider_helpers.dart';

class OpenAIProvider implements AIProvider {
  @override
  String get id => 'openai';

  @override
  String get name => 'OpenAI';

  @override
  Future<List<AiModel>> fetchModels(String apiKey, {String? baseUrl}) async {
    final effectiveBase = (baseUrl != null && baseUrl.isNotEmpty) ? baseUrl : 'https://api.openai.com/v1';
    final response = await http.get(
      Uri.parse('$effectiveBase/models'),
      headers: {'Authorization': 'Bearer $apiKey'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch OpenAI models: ${response.statusCode}');
    }

    final data = jsonDecode(response.body);
    final models = data['data'] as List;

    return models.map((m) {
      return AiModel(
        id: 'openai-${m['id']}',
        name: m['id'],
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
    final effectiveBase = (baseUrl != null && baseUrl.isNotEmpty) ? baseUrl : 'https://api.openai.com/v1';
    final payloadMessages = CloudProviderHelpers.buildOpenAiCompatibleMessages(messages.cast());

    final response = await http.post(
      Uri.parse('$effectiveBase/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': model.modelIdentifier,
        'messages': payloadMessages,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('OpenAI Error: ${response.body}');
    }

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    return ModelResponse.fromRaw(data['choices'][0]['message']['content'].toString());
  }
}
