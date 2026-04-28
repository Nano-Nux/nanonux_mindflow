import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ai_provider.dart';
import 'cloud/openai_provider.dart';
import 'cloud/gemini_provider.dart';
import 'cloud/anthropic_provider.dart';
import 'cloud/open_router_provider.dart';
import 'remote/remote_provider.dart';

class ProviderRegistry {
  final Map<String, AIProvider> _providers = {};

  ProviderRegistry() {
    _registerDefaultProviders();
  }

  void _registerDefaultProviders() {
    registerProvider(OpenAIProvider());
    registerProvider(GeminiProvider());
    registerProvider(AnthropicProvider());
    registerProvider(OpenRouterProvider());
    registerProvider(RemoteProvider());
  }

  void registerProvider(AIProvider provider) {
    _providers[provider.id] = provider;
  }

  AIProvider? getProvider(String id) => _providers[id];

  List<AIProvider> getAllProviders() => _providers.values.toList();
}

final globalProviderRegistry = Provider<ProviderRegistry>((ref) {
  return ProviderRegistry();
});
