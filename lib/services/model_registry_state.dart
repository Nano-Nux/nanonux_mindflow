import '../models/ai_model.dart';

class ModelRegistryState {
  final List<AiModel> models;
  final String? activeModelId;

  const ModelRegistryState({
    this.models = const [],
    this.activeModelId,
  });

  ModelRegistryState copyWith({
    List<AiModel>? models,
    String? activeModelId,
  }) {
    return ModelRegistryState(
      models: models ?? this.models,
      activeModelId: activeModelId ?? this.activeModelId,
    );
  }
}

class ModelRegistrySnapshot {
  final List<AiModel> models;
  final String? activeModelId;

  const ModelRegistrySnapshot({required this.models, required this.activeModelId});
}