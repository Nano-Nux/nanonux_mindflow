import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/ai_model.dart';
import '../../models/model_response.dart';
import '../../models/message.dart';
import '../ai_provider.dart';
import '../provider_message_utils.dart';

class RemoteProvider implements AIProvider {
  @override
  String get id => 'remote';

  @override
  String get name => 'Remote AI';

  @override
  Future<List<AiModel>> fetchModels(String apiKey, {String? baseUrl}) async {
    if (baseUrl == null || baseUrl.isEmpty) {
      throw Exception('Base URL is required for RemoteProvider');
    }

    try {
      final openAiUrl = baseUrl.endsWith('/v1') ? baseUrl : '$baseUrl/v1';
      final res = await http.get(
        Uri.parse('$openAiUrl/models'),
        headers: apiKey.isNotEmpty ? {'Authorization': 'Bearer $apiKey'} : {},
      ).timeout(const Duration(seconds: 5));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['data'] != null) {
          final models = data['data'] as List;
          return models.map((m) => AiModel(
                id: 'remote-oai-${m['id']}',
                name: m['id'],
                source: ModelSource.remote,
                provider: id,
                modelIdentifier: m['id'],
                baseUrl: openAiUrl,
              )).toList();
        }
      }
    } catch (_) {}

    final ollamaUrl = baseUrl;
    final res = await http.get(Uri.parse('$ollamaUrl/api/tags'))
        .timeout(const Duration(seconds: 5));

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final models = data['models'] as List;
      return models.map((m) => AiModel(
            id: 'remote-ollama-${m['name']}',
            name: m['name'],
            source: ModelSource.remote,
            provider: id,
            modelIdentifier: m['name'],
            baseUrl: ollamaUrl,
            config: {'type': 'ollama'},
          )).toList();
    }

    throw Exception('Failed to fetch remote models from $baseUrl');
  }

  @override
  Future<ModelResponse> sendMessage(
    List<Message> messages,
    AiModel model,
    String apiKey, {
    String? baseUrl,
  }) async {
    final activeBaseUrl = baseUrl ?? model.baseUrl;
    if (activeBaseUrl == null || activeBaseUrl.isEmpty) {
      throw Exception('Base URL is missing');
    }

    final isOllama = model.config['type'] == 'ollama';

    if (isOllama) {
      final payloadMessages = messages.map((m) {
        return {
          'role': m.role.name,
          'content': m.type == MessageType.text ? m.content : attachmentLabelFor(m),
        };
      }).toList();

      final res = await http.post(
        Uri.parse('$activeBaseUrl/api/chat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'model': model.modelIdentifier,
          'messages': payloadMessages,
          'stream': false,
        }),
      );

      if (res.statusCode != 200) throw Exception('Ollama error: ${res.statusCode}');
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      return ModelResponse.fromRaw(data['message']['content'].toString());

    } else {
      final payloadMessages = messages.map((m) {
        if (m.type == MessageType.text) {
          return {
            'role': m.role.name,
            'content': m.content,
          };
        }

        final imageDataUri = isImagePath(m.content) ? fileToDataUri(m.content) : null;
        if (m.role == MessageRole.user && imageDataUri != null) {
          return {
            'role': 'user',
            'content': [
              {
                'type': 'text',
                'text': attachmentLabelFor(m),
              },
              {
                'type': 'image_url',
                'image_url': {'url': imageDataUri},
              },
            ],
          };
        }

        return {
          'role': m.role.name,
          'content': attachmentLabelFor(m),
        };
      }).toList();

      final res = await http.post(
        Uri.parse('$activeBaseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          if (apiKey.isNotEmpty) 'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': model.modelIdentifier,
          'messages': payloadMessages,
          'stream': false,
        }),
      );

      if (res.statusCode != 200) throw Exception('Remote OpenAI error: ${res.statusCode}');
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      return ModelResponse.fromRaw(data['choices'][0]['message']['content'].toString());
    }
  }
}
