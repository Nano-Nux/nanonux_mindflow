import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ai_model.dart';
import 'model_registry.dart';
import 'local_model_runtime_service.dart';

class ModelImportService {
  Future<void> importModel(WidgetRef ref) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['gguf', 'bin'],
    );

    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      final fileName = result.files.single.name;
      final ext = result.files.single.extension?.toLowerCase() ?? '';

      final runtime = LocalModelRuntimeService.suggestRuntime(
        fileName: fileName,
        extension: ext,
      );

      final fileSizeMB = (await file.length()) ~/ (1024 * 1024);

      final dir = await getApplicationSupportDirectory();
      final modelsDir = Directory(p.join(dir.path, 'app_data', 'models'));
      if (!await modelsDir.exists()) {
        await modelsDir.create(recursive: true);
      }

      final savedFile = await file.copy(p.join(modelsDir.path, fileName));

      final aiModel = AiModel(
        id: 'local-${DateTime.now().millisecondsSinceEpoch}',
        name: fileName,
        source: ModelSource.local,
        provider: 'local',
        modelIdentifier: savedFile.path,
        aiRuntimeType: runtime,
        modelPath: savedFile.path,
        requiredRam: fileSizeMB + 1024,
        modelSize: fileSizeMB,
        isImported: true,
        config: {'format': ext, 'runtimeSuggestion': runtime},
      );

      ref.read(modelRegistryProvider.notifier).registerModel(aiModel);
      ref.read(modelRegistryProvider.notifier).setActiveModel(aiModel.id);
    }
  }
}

final modelImportServiceProvider = Provider((ref) => ModelImportService());
