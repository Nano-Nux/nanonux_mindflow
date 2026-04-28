import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/ai_model.dart';
import '../services/api_key_service.dart';
import '../services/local_model_runtime_service.dart';
import '../services/model_registry.dart';
import '../services/provider_api_service.dart';
import 'model_settings/model_source_card.dart';

class ModelSettingsScreen extends ConsumerStatefulWidget {
  const ModelSettingsScreen({super.key});

  @override
  ConsumerState<ModelSettingsScreen> createState() => _ModelSettingsScreenState();
}

class _ModelSettingsScreenState extends ConsumerState<ModelSettingsScreen> {
  ModelSource? _selectedSource;
  CloudProvider? _selectedProvider;

  final _apiKeyController = TextEditingController();
  final _customBaseUrlController = TextEditingController();
  final _customModelIdController = TextEditingController();
  final _customNameController = TextEditingController();

  bool _isLoadingModels = false;
  String? _apiError;
  List<ProviderModel> _fetchedModels = [];
  ProviderModel? _selectedFetchedModel;

  @override
  void dispose() {
    _apiKeyController.dispose();
    _customBaseUrlController.dispose();
    _customModelIdController.dispose();
    _customNameController.dispose();
    super.dispose();
  }

  void _resetFlow() {
    setState(() {
      _selectedSource = null;
      _selectedProvider = null;
      _apiKeyController.clear();
      _customBaseUrlController.clear();
      _customModelIdController.clear();
      _customNameController.clear();
      _fetchedModels = [];
      _selectedFetchedModel = null;
      _apiError = null;
      _isLoadingModels = false;
    });
  }

  Future<void> _loadApiKeyForProvider(String providerId) async {
    final storedKey = await ref.read(apiKeyServiceProvider).getKey(providerId);
    if (!mounted) return;

    if (storedKey != null && storedKey.apiKey.isNotEmpty) {
      setState(() {
        _apiKeyController.text = storedKey.apiKey;
      });
    }
  }

  Future<void> _fetchCloudModels() async {
    if (_selectedProvider == null) return;

    final apiKey = _apiKeyController.text.trim();
    if (_selectedProvider!.requiresModelFetch && apiKey.isEmpty) {
      setState(() => _apiError = 'API Key is required to fetch models');
      return;
    }

    setState(() {
      _isLoadingModels = true;
      _apiError = null;
      _fetchedModels = [];
      _selectedFetchedModel = null;
    });

    try {
      final models = await ref.read(providerApiServiceProvider).fetchModels(_selectedProvider!, apiKey);
      if (!mounted) return;

      setState(() {
        _fetchedModels = models;
        if (models.isNotEmpty) {
          _selectedFetchedModel = models.first;
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _apiError = error.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoadingModels = false);
      }
    }
  }

  Future<void> _saveCloudModel() async {
    if (_selectedProvider == null || _selectedFetchedModel == null) return;

    final apiKey = _apiKeyController.text.trim();
    if (apiKey.isNotEmpty) {
      await ref.read(apiKeyServiceProvider).saveKey(
            ApiKeyData(
              provider: _selectedProvider!.id,
              apiKey: apiKey,
            ),
          );
    }

    if (!mounted) return;

    final newModel = AiModel(
      id: const Uuid().v4(),
      name: _selectedFetchedModel!.name,
      source: ModelSource.cloud,
      provider: _selectedProvider!.id,
      modelIdentifier: _selectedFetchedModel!.id,
      baseUrl: _selectedProvider!.defaultBaseUrl,
      apiKey: null,
    );

    await ref.read(modelRegistryProvider.notifier).registerModel(newModel);
    await ref.read(modelRegistryProvider.notifier).setActiveModel(newModel.id);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saved and activated ${newModel.name}')));
    _resetFlow();
  }

  Future<void> _saveRemoteModel() async {
    final name = _customNameController.text.trim();
    final baseUrl = _customBaseUrlController.text.trim();
    final modelId = _customModelIdController.text.trim();
    final apiKey = _apiKeyController.text.trim();

    if (name.isEmpty || baseUrl.isEmpty || modelId.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all required fields')));
      return;
    }

    if (apiKey.isNotEmpty) {
      await ref.read(apiKeyServiceProvider).saveKey(
            ApiKeyData(
              provider: 'custom',
              apiKey: apiKey,
              baseUrl: baseUrl,
            ),
          );
    }

    if (!mounted) return;

    final newModel = AiModel(
      id: const Uuid().v4(),
      name: name,
      source: ModelSource.remote,
      provider: 'custom',
      modelIdentifier: modelId,
      baseUrl: baseUrl,
      apiKey: null,
    );

    await ref.read(modelRegistryProvider.notifier).registerModel(newModel);
    await ref.read(modelRegistryProvider.notifier).setActiveModel(newModel.id);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saved and activated ${newModel.name}')));
    _resetFlow();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Model Settings'),
        leading: _selectedSource != null
            ? IconButton(icon: const Icon(Icons.arrow_back), onPressed: _resetFlow)
            : IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
      ),
      body: _selectedSource == null ? _buildMainView() : _buildSetupView(),
    );
  }

  Widget _buildMainView() {
    final activeModel = ref.watch(modelRegistryProvider).maybeWhen(
          data: (data) {
            if (data.models.isEmpty) {
              return null;
            }

            final activeId = data.activeModelId;
            if (activeId != null) {
              try {
                return data.models.firstWhere((model) => model.id == activeId);
              } catch (_) {
                return data.models.first;
              }
            }

            return data.models.first;
          },
          orElse: () => null,
        );

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('CURRENT SYSTEM MODEL', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 8),
          if (activeModel != null)
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          activeModel.source == ModelSource.local
                              ? Icons.computer
                              : activeModel.source == ModelSource.cloud
                                  ? Icons.cloud
                                  : Icons.public,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            activeModel.name,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('Provider: ${activeModel.provider.toUpperCase()}'),
                    Text('ID: ${activeModel.modelIdentifier}'),
                  ],
                ),
              ),
            )
          else
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: Text('No active model selected. Please select one below.'),
              ),
            ),
          const SizedBox(height: 32),
          const Text('SELECT A NEW MODEL', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 16),
          ModelSourceCard(
            title: 'Cloud Managed Providers',
            subtitle: 'Gemini, ChatGPT, OpenRouter, Minimax...',
            icon: Icons.cloud_outlined,
            onTap: () => setState(() => _selectedSource = ModelSource.cloud),
          ),
          const SizedBox(height: 12),
          ModelSourceCard(
            title: 'Local On-Device Models',
            subtitle: LocalModelRuntimeService.recommendationText(runtime: 'llama_cpp'),
            icon: Icons.computer_outlined,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Use Installed Models to import/download local models. Recommended runtime: llama.cpp for GGUF/BIN.')),
              );
            },
          ),
          const SizedBox(height: 12),
          ModelSourceCard(
            title: 'Remote Custom Endpoint',
            subtitle: 'Any OpenAI-compatible custom server',
            icon: Icons.dns_outlined,
            onTap: () => setState(() => _selectedSource = ModelSource.remote),
          ),
        ],
      ),
    );
  }

  Widget _buildSetupView() {
    if (_selectedSource == ModelSource.cloud) {
      return _selectedProvider == null ? _buildCloudProviderSelection() : _buildCloudProviderSetup();
    }

    if (_selectedSource == ModelSource.remote) {
      return _buildRemoteSetup();
    }

    return const SizedBox.shrink();
  }

  Widget _buildCloudProviderSelection() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('SELECT CLOUD PROVIDER', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
        const SizedBox(height: 16),
        ...cloudProviders.map(
          (provider) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: ListTile(
              title: Text(provider.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(provider.defaultBaseUrl, style: const TextStyle(fontSize: 12)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Theme.of(context).dividerColor),
              ),
              onTap: () {
                setState(() => _selectedProvider = provider);
                _loadApiKeyForProvider(provider.id);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCloudProviderSetup() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, size: 20),
              onPressed: () => setState(() {
                _selectedProvider = null;
                _fetchedModels = [];
                _selectedFetchedModel = null;
                _apiError = null;
                _apiKeyController.clear();
              }),
            ),
            Text(_selectedProvider!.name.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 16),
        if (_selectedProvider!.requiresModelFetch) ...[
          const Text('1. Enter API Key', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _apiKeyController,
            obscureText: true,
            decoration: InputDecoration(
              hintText: 'sk-...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _isLoadingModels ? null : _fetchCloudModels,
              child: _isLoadingModels
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Fetch Available Models'),
            ),
          ),
        ],
        if (_apiError != null)
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Text(_apiError!, style: const TextStyle(color: Colors.red)),
          ),
        if (_fetchedModels.isNotEmpty || !_selectedProvider!.requiresModelFetch) ...[
          const SizedBox(height: 32),
          const Text('2. Select Specific Model', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          DropdownButtonFormField<ProviderModel>(
            isExpanded: true,
            initialValue: _selectedFetchedModel,
            decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            items: (_selectedProvider!.requiresModelFetch ? _fetchedModels : _selectedProvider!.hardcodedModels)
                .map(
                  (model) => DropdownMenuItem<ProviderModel>(
                    value: model,
                    child: Text('${model.name} (${model.id})', overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedFetchedModel = value);
              }
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _selectedFetchedModel == null ? null : _saveCloudModel,
              child: const Text('Save and Activate Config'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRemoteSetup() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('CUSTOM REMOTE ENDPOINT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
        const SizedBox(height: 16),
        TextField(
          controller: _customNameController,
          decoration: InputDecoration(
            labelText: 'Display Name (e.g. My Private Server)',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _customBaseUrlController,
          decoration: InputDecoration(
            labelText: 'Base URL (e.g. http://192.168.1.5:8080/v1)',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _customModelIdController,
          decoration: InputDecoration(
            labelText: 'Model ID (e.g. my-custom-model)',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _apiKeyController,
          obscureText: true,
          decoration: InputDecoration(
            labelText: 'API Key (Optional)',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _saveRemoteModel,
            child: const Text('Save and Activate Endpoint'),
          ),
        ),
      ],
    );
  }
}