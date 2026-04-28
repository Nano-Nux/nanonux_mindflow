import 'package:flutter/foundation.dart';

enum ModelSource { local, cloud, remote }

@immutable
class AiModel {
  final String id;
  final String name;
  final ModelSource source;
  final String provider;
  final String modelIdentifier;
  final String? baseUrl;
  final String? apiKey;

  /// The runtime type for local models: 'llama_cpp', 'mlc', 'mediapipe'
  final String? aiRuntimeType;
  final String? modelPath;
  final int? requiredRam; // MB
  final int? modelSize;   // MB
  final bool isImported;

  final Map<String, dynamic> config;

  const AiModel({
    required this.id,
    required this.name,
    required this.source,
    required this.provider,
    required this.modelIdentifier,
    this.baseUrl,
    this.apiKey,
    this.aiRuntimeType,
    this.modelPath,
    this.requiredRam,
    this.modelSize,
    this.isImported = false,
    this.config = const {},
  });

  AiModel copyWith({
    String? id,
    String? name,
    ModelSource? source,
    String? provider,
    String? modelIdentifier,
    String? baseUrl,
    String? apiKey,
    String? aiRuntimeType,
    String? modelPath,
    int? requiredRam,
    int? modelSize,
    bool? isImported,
    Map<String, dynamic>? config,
  }) {
    return AiModel(
      id: id ?? this.id,
      name: name ?? this.name,
      source: source ?? this.source,
      provider: provider ?? this.provider,
      modelIdentifier: modelIdentifier ?? this.modelIdentifier,
      baseUrl: baseUrl ?? this.baseUrl,
      apiKey: apiKey ?? this.apiKey,
      aiRuntimeType: aiRuntimeType ?? this.aiRuntimeType,
      modelPath: modelPath ?? this.modelPath,
      requiredRam: requiredRam ?? this.requiredRam,
      modelSize: modelSize ?? this.modelSize,
      isImported: isImported ?? this.isImported,
      config: config ?? this.config,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'source': source.name,
      'provider': provider,
      'modelIdentifier': modelIdentifier,
      'baseUrl': baseUrl,
      'aiRuntimeType': aiRuntimeType,
      'modelPath': modelPath,
      'requiredRam': requiredRam,
      'modelSize': modelSize,
      'isImported': isImported,
      'config': config,
    };
  }

  factory AiModel.fromJson(Map<String, dynamic> json) {
    return AiModel(
      id: json['id'] as String,
      name: json['name'] as String,
      source: ModelSource.values.firstWhere(
        (e) => e.name == json['source'],
        orElse: () => ModelSource.cloud,
      ),
      provider: json['provider'] as String,
      modelIdentifier: json['modelIdentifier'] as String,
      baseUrl: json['baseUrl'] as String?,
      aiRuntimeType: json['aiRuntimeType'] as String?,
      modelPath: json['modelPath'] as String?,
      requiredRam: json['requiredRam'] as int?,
      modelSize: json['modelSize'] as int?,
      isImported: json['isImported'] as bool? ?? false,
      config: Map<String, dynamic>.from(json['config'] ?? {}),
    );
  }
}
