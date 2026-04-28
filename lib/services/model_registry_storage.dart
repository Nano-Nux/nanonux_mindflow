import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/ai_model.dart';
import 'model_registry_state.dart';

class ModelRegistryStorage {
  static const String _storageFileName = 'model_registry.json';

  Future<File> _file() async {
    final directory = await getApplicationSupportDirectory();
    final registryDirectory = Directory(p.join(directory.path, 'app_data'));
    if (!await registryDirectory.exists()) {
      await registryDirectory.create(recursive: true);
    }
    return File(p.join(registryDirectory.path, _storageFileName));
  }

  Future<ModelRegistrySnapshot> load() async {
    final file = await _file();
    if (!await file.exists()) {
      return const ModelRegistrySnapshot(models: [], activeModelId: null);
    }

    try {
      final decoded = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      final rawModels = (decoded['models'] as List?) ?? const [];
      var needsRewrite = false;
      final models = rawModels.map((item) {
        final map = Map<String, dynamic>.from(item as Map);
        if (map.containsKey('apiKey') && map['apiKey'] != null) {
          needsRewrite = true;
        }
        return AiModel.fromJson(map);
      }).toList();
      final activeModelId = decoded['activeModelId'] as String?;

      if (needsRewrite) {
        await save(models, activeModelId);
      }

      return ModelRegistrySnapshot(models: models, activeModelId: activeModelId);
    } catch (_) {
      return const ModelRegistrySnapshot(models: [], activeModelId: null);
    }
  }

  Future<void> save(List<AiModel> models, String? activeModelId) async {
    final file = await _file();
    final payload = <String, dynamic>{
      'activeModelId': activeModelId,
      'models': models.map((model) => model.toJson()).toList(),
    };
    await file.writeAsString(jsonEncode(payload));
  }
}