import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/ai_model.dart';

import 'model_registry_state.dart';
import 'model_registry_storage.dart';

final modelRegistryStorageProvider = Provider<ModelRegistryStorage>((ref) {
  return ModelRegistryStorage();
});

class ModelRegistryNotifier extends AsyncNotifier<ModelRegistryState> {
  static const _uuid = Uuid();

  late final ModelRegistryStorage _storage;

  @override
  Future<ModelRegistryState> build() async {
    _storage = ref.read(modelRegistryStorageProvider);
    final snapshot = await _storage.load();

    if (snapshot.models.isEmpty) {
      return const ModelRegistryState();
    }

    final activeModelId = snapshot.models.any((model) => model.id == snapshot.activeModelId)
        ? snapshot.activeModelId
        : snapshot.models.first.id;

    if (activeModelId != snapshot.activeModelId) {
      await _storage.save(snapshot.models, activeModelId);
    }

    return ModelRegistryState(models: snapshot.models, activeModelId: activeModelId);
  }

  ModelRegistryState get _state => state.asData?.value ?? const ModelRegistryState();

  Future<void> _persist(ModelRegistryState nextState) async {
    await _storage.save(nextState.models, nextState.activeModelId);
  }

  Future<void> registerModel(AiModel model) async {
    final newModel = model.id.isEmpty ? model.copyWith(id: _uuid.v4()) : model;
    final currentState = _state;
    final updatedModels = [...currentState.models.where((existing) => existing.id != newModel.id), newModel];
    final updatedActiveModelId = currentState.activeModelId ?? newModel.id;
    final nextState = ModelRegistryState(models: updatedModels, activeModelId: updatedActiveModelId);
    state = AsyncData(nextState);
    await _persist(nextState);
  }

  List<AiModel> listModels() => _state.models;

  AiModel? getModelById(String id) {
    try {
      return _state.models.firstWhere((model) => model.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> deleteModel(String id) async {
    final currentState = _state;
    final updatedModels = currentState.models.where((model) => model.id != id).toList();
    String? updatedActiveModelId = currentState.activeModelId;

    if (updatedActiveModelId == id) {
      updatedActiveModelId = updatedModels.isNotEmpty ? updatedModels.first.id : null;
    }

    final nextState = ModelRegistryState(models: updatedModels, activeModelId: updatedActiveModelId);
    state = AsyncData(nextState);
    await _persist(nextState);
  }

  Future<void> setActiveModel(String id) async {
    if (!_state.models.any((model) => model.id == id)) {
      return;
    }

    final nextState = _state.copyWith(activeModelId: id);
    state = AsyncData(nextState);
    await _persist(nextState);
  }

  AiModel? getActiveModel() {
    final currentState = _state;
    if (currentState.activeModelId != null) {
      return getModelById(currentState.activeModelId!);
    }
    if (currentState.models.isNotEmpty) {
      return currentState.models.first;
    }
    return null;
  }

  String? get activeModelId => _state.activeModelId;
}

final modelRegistryProvider = AsyncNotifierProvider<ModelRegistryNotifier, ModelRegistryState>(ModelRegistryNotifier.new);
