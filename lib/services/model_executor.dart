import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ai_model.dart';
import '../models/model_response.dart';
import '../models/message.dart';
import '../providers/provider_registry.dart';
import 'api_key_service.dart';
import 'local_model_runtime_service.dart';

class ModelExecutor {
  final ProviderRegistry _registry;
  final APIKeyService _apiKeyService;

  ModelExecutor(this._registry, this._apiKeyService);

  Future<ModelResponse> execute(AiModel model, List<Message> messages) async {
    final providerId = model.provider;
    
    if (model.source == ModelSource.local) {
      await Future.delayed(const Duration(seconds: 1));
      final runtime = LocalModelRuntimeService.suggestRuntime(
        fileName: model.modelPath ?? model.modelIdentifier,
        explicitRuntime: model.aiRuntimeType,
      );
      final recommendation = LocalModelRuntimeService.recommendationText(
        runtime: runtime,
        fileName: model.modelPath ?? model.modelIdentifier,
      );
      return ModelResponse.text(
        'Local AI execution is not wired yet for ${model.name}. $recommendation',
      );
    }

    final provider = _registry.getProvider(providerId);
    if (provider == null) {
      throw Exception('Provider $providerId not found in registry');
    }

    String finalApiKey = model.apiKey ?? '';
    if (finalApiKey.isEmpty) {
      final storedKey = await _apiKeyService.getKey(providerId);
      finalApiKey = storedKey?.apiKey ?? '';
    }

    final multimodalInstructions = Message(
      id: 'system-multimodal-contract',
      conversationId: messages.isNotEmpty ? messages.first.conversationId : 'system',
      role: MessageRole.system,
      type: MessageType.text,
      content: '''
You are a multimodal assistant. You can answer with plain text, markdown, HTML, or a structured JSON envelope.
When returning anything other than plain text, output exactly one JSON object with this shape:
{"type":"text|voice|image|video|audio|file","content":"response content or URL/path","metadata":{}}

Rules:
- Use "text" for normal replies, code, and HTML snippets.
- Use "voice" when the reply should be spoken aloud; put the spoken text in content.
- Use "image", "video", "audio", or "file" when the response points to media or file content.
- Keep plain text responses concise and helpful.
''',
      timestamp: DateTime.now(),
      status: MessageStatus.success,
    );

    final providerResponse = await provider.sendMessage(
      [multimodalInstructions, ...messages],
      model,
      finalApiKey,
      baseUrl: model.baseUrl,
    );

    return providerResponse;
  }
}

final modelExecutorProvider = Provider<ModelExecutor>((ref) {
  final registry = ref.read(globalProviderRegistry);
  final keyService = ref.read(apiKeyServiceProvider);
  return ModelExecutor(registry, keyService);
});
