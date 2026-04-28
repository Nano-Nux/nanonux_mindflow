import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CatalogModel {
  final String id;
  final String name;
  final String description;
  final String runtime;
  final String format;
  final int sizeMB;
  final int requiredRamMB;
  final String downloadUrl;
  final List<String> tags;

  CatalogModel({
    required this.id,
    required this.name,
    required this.description,
    required this.runtime,
    required this.format,
    required this.sizeMB,
    required this.requiredRamMB,
    required this.downloadUrl,
    required this.tags,
  });

  factory CatalogModel.fromJson(Map<String, dynamic> json) {
    return CatalogModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      runtime: json['runtime'] as String,
      format: json['format'] as String,
      sizeMB: (json['sizeMB'] as num).toInt(),
      requiredRamMB: (json['requiredRamMB'] as num).toInt(),
      downloadUrl: json['downloadUrl'] as String,
      tags: List<String>.from(json['tags'] ?? []),
    );
  }
}

class ModelCatalogService {
  List<CatalogModel> _catalog = [];

  Future<void> fetchCatalog() async {
    try {
      final jsonString = await rootBundle.loadString('assets/models.json');
      final list = jsonDecode(jsonString) as List;
      _catalog = list.map((e) => CatalogModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      _catalog = [];
    }
  }

  List<CatalogModel> getAllModels() => List.unmodifiable(_catalog);

  List<CatalogModel> filterByRuntime(String runtime) {
    return _catalog.where((m) => m.runtime == runtime).toList();
  }

  List<CatalogModel> filterByTag(String tag) {
    return _catalog.where((m) => m.tags.contains(tag)).toList();
  }
}

final modelCatalogProvider = Provider<ModelCatalogService>((ref) {
  return ModelCatalogService();
});

final catalogFutureProvider = FutureProvider<List<CatalogModel>>((ref) async {
  final service = ref.read(modelCatalogProvider);
  await service.fetchCatalog();
  return service.getAllModels();
});
