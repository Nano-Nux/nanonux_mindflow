import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/ai_model.dart';
import '../../models/model_response.dart';
import '../ai_provider.dart';
import 'cloud_provider_helpers.dart';

class AnthropicProvider implements AIProvider {
  @override
  String get id => 'anthropic';

  @override
  String get name => 'Anthropic';

  @override
  Future<List<AiModel>> fetchModels(String apiKey, {String? baseUrl}) async {
    return [
      AiModel(id: 'claude-3-opus', name: 'Claude 3 Opus', source: ModelSource.cloud, provider: id, modelIdentifier: 'claude-3-opus-20240229'),
      AiModel(id: 'claude-3-sonnet', name: 'Claude 3 Sonnet', source: ModelSource.cloud, provider: id, modelIdentifier: 'claude-3-sonnet-20240229'),
      AiModel(id: 'claude-3-haiku', name: 'Claude 3 Haiku', source: ModelSource.cloud, provider: id, modelIdentifier: 'claude-3-haiku-20240307'),
      AiModel(id: 'claude-3-5-sonnet', name: 'Claude 3.5 Sonnet', source: ModelSource.cloud, provider: id, modelIdentifier: 'claude-3-5-sonnet-20240620'),
    ];
  }

  @override
  Future<ModelResponse> sendMessage(
    List messages,
    AiModel model,
    String apiKey, {
    String? baseUrl,
  }) async {
    final effectiveBase = (baseUrl != null && baseUrl.isNotEmpty) ? baseUrl : 'https://api.anthropic.com/v1';
    final payload = CloudProviderHelpers.buildAnthropicMessages(messages.cast());

    final body = <String, dynamic>{
      'model': model.modelIdentifier,
      'messages': payload.messages,
      'max_tokens': 4096,
    };
    if (payload.systemPrompt != null) body['system'] = payload.systemPrompt;

    final response = await http.post(
      Uri.parse('$effectiveBase/messages'),
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': apiKey,
        'anthropic-version': '2023-06-01',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode != 200) {
      throw Exception('Anthropic Error: ${response.body}');
    }

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    return ModelResponse.fromRaw(data['content'][0]['text'].toString());
  }
}
