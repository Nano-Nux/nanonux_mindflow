import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CloudProvider {
  final String id;
  final String name;
  final String defaultBaseUrl;
  final bool requiresModelFetch;
  final List<ProviderModel> hardcodedModels;

  const CloudProvider({
    required this.id,
    required this.name,
    required this.defaultBaseUrl,
    required this.requiresModelFetch,
    this.hardcodedModels = const [],
  });
}

class ProviderModel {
  final String id;
  final String name;

  const ProviderModel({required this.id, required this.name});
}

final cloudProviders = [
  const CloudProvider(
    id: 'openai',
    name: 'OpenAI (ChatGPT)',
    defaultBaseUrl: 'https://api.openai.com/v1',
    requiresModelFetch: true,
  ),
  const CloudProvider(
    id: 'gemini',
    name: 'Google Gemini',
    defaultBaseUrl: 'https://generativelanguage.googleapis.com/v1beta',
    requiresModelFetch: true,
  ),
  const CloudProvider(
    id: 'openrouter',
    name: 'OpenRouter',
    defaultBaseUrl: 'https://openrouter.ai/api/v1',
    requiresModelFetch: true,
  ),
  const CloudProvider(
    id: 'anthropic',
    name: 'Anthropic (Claude)',
    defaultBaseUrl: 'https://api.anthropic.com/v1',
    requiresModelFetch: false,
    hardcodedModels: [
      ProviderModel(id: 'claude-3-opus-20240229', name: 'Claude 3 Opus'),
      ProviderModel(id: 'claude-3-sonnet-20240229', name: 'Claude 3 Sonnet'),
      ProviderModel(id: 'claude-3-haiku-20240307', name: 'Claude 3 Haiku'),
    ],
  ),
  const CloudProvider(
    id: 'minimax',
    name: 'Minimax',
    defaultBaseUrl: 'https://api.minimax.chat/v1',
    requiresModelFetch: false,
    hardcodedModels: [
      ProviderModel(id: 'abab6.5-chat', name: 'ABAB 6.5 (Chat)'),
      ProviderModel(id: 'abab6.5s-chat', name: 'ABAB 6.5s (Chat)'),
      ProviderModel(id: 'abab5.5-chat', name: 'ABAB 5.5 (Chat)'),
    ],
  ),
  const CloudProvider(
    id: 'groq',
    name: 'Groq',
    defaultBaseUrl: 'https://api.groq.com/openai/v1',
    requiresModelFetch: true,
  )
];

class ProviderApiService {
  Future<List<ProviderModel>> fetchModels(CloudProvider provider, String apiKey) async {
    if (!provider.requiresModelFetch) {
      return provider.hardcodedModels;
    }

    try {
      if (provider.id == 'gemini') {
        return await _fetchGeminiModels(apiKey);
      } else if (provider.id == 'openrouter') {
        return await _fetchOpenRouterModels(apiKey);
      } else if (provider.id == 'openai' || provider.id == 'groq') {
        return await _fetchOpenAICompatibleModels(provider.defaultBaseUrl, apiKey);
      }
    } catch (e) {
      throw Exception('Failed to fetch models: $e');
    }
    
    return [];
  }

  Future<List<ProviderModel>> _fetchOpenAICompatibleModels(String baseUrl, String apiKey) async {
    final response = await http.get(
      Uri.parse('$baseUrl/models'),
      headers: {'Authorization': 'Bearer $apiKey'},
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final List data = json['data'] ?? [];
      return data.map((e) => ProviderModel(
        id: e['id'], 
        name: e['id'] // OpenAI usually just provides ID
      )).toList()..sort((a, b) => a.name.compareTo(b.name));
    } else {
      throw Exception('API Error: ${response.statusCode}');
    }
  }

  Future<List<ProviderModel>> _fetchOpenRouterModels(String apiKey) async {
    final response = await http.get(
      Uri.parse('https://openrouter.ai/api/v1/models'),
      headers: {'Authorization': 'Bearer $apiKey'},
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final List data = json['data'] ?? [];
      return data.map((e) => ProviderModel(
        id: e['id'], 
        name: e['name'] ?? e['id'],
      )).toList()..sort((a, b) => a.name.compareTo(b.name));
    } else {
      throw Exception('API Error: ${response.statusCode}');
    }
  }

  Future<List<ProviderModel>> _fetchGeminiModels(String apiKey) async {
    final response = await http.get(
      Uri.parse('https://generativelanguage.googleapis.com/v1beta/models?key=$apiKey'),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final List data = json['models'] ?? [];
      // Filter out non-text models typically
      final textModels = data.where((e) => (e['supportedGenerationMethods'] as List?)?.contains('generateContent') ?? false);
      return textModels.map((e) {
        String id = (e['name'] as String).replaceFirst('models/', '');
        return ProviderModel(
          id: id, 
          name: e['displayName'] ?? id,
        );
      }).toList()..sort((a, b) => a.name.compareTo(b.name));
    } else {
      throw Exception('API Error: ${response.statusCode}');
    }
  }
}

final providerApiServiceProvider = Provider((ref) => ProviderApiService());
