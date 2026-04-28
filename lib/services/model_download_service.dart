import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import '../models/ai_model.dart';
import 'model_registry.dart';
import '../state/download_state.dart';
import 'model_catalog_service.dart';
import 'local_model_runtime_service.dart';

class ModelDownloadService {
  final Dio _dio = Dio();

  Future<void> downloadModel(CatalogModel model, WidgetRef ref) async {
    final notifier = ref.read(downloadProvider.notifier);
    notifier.startDownload(model.id);

    try {
      final dir = await getApplicationSupportDirectory();
      final modelsDir = Directory(p.join(dir.path, 'app_data', 'models'));
      if (!await modelsDir.exists()) {
        await modelsDir.create(recursive: true);
      }
      
      final fileName = model.downloadUrl.split('/').last;
      final savePath = p.join(modelsDir.path, fileName);
      
      final file = File(savePath);
      int startByte = 0;
      
      if (await file.exists()) {
        startByte = await file.length();
      }

      final options = Options(
        responseType: ResponseType.stream,
        headers: startByte > 0 ? {'Range': 'bytes=$startByte-'} : null,
      );

      final response = await _dio.get(model.downloadUrl, options: options);

      final sink = file.openWrite(mode: startByte > 0 ? FileMode.append : FileMode.write);
      int totalBytes = startByte + (int.tryParse(response.headers.value(HttpHeaders.contentLengthHeader) ?? '0') ?? 0);
      int downloadedBytes = startByte;

      final stream = response.data.stream as Stream<List<int>>;

      await for (var chunk in stream) {
        sink.add(chunk);
        downloadedBytes += chunk.length;
        if (totalBytes > 0) {
          notifier.updateProgress(downloadedBytes / totalBytes);
        }
      }

      await sink.close();
      notifier.finishDownload();

      final localModel = AiModel(
        id: model.id,
        name: model.name,
        source: ModelSource.local,
        provider: 'local',
        modelIdentifier: savePath,
        aiRuntimeType: LocalModelRuntimeService.suggestRuntime(
          fileName: fileName,
          explicitRuntime: model.runtime,
          extension: model.format,
        ),
        modelPath: savePath,
        requiredRam: model.requiredRamMB,
        modelSize: model.sizeMB,
        isImported: false,
        config: {
          'format': model.format,
          'downloadUrl': model.downloadUrl,
          'tags': model.tags,
          'runtimeSuggestion': LocalModelRuntimeService.recommendationText(
            runtime: model.runtime,
            fileName: fileName,
          ),
        },
      );

      await ref.read(modelRegistryProvider.notifier).registerModel(localModel);
      await ref.read(modelRegistryProvider.notifier).setActiveModel(localModel.id);

    } catch (e) {
      notifier.errorDownload();
      // Fallback
      await fallbackToBrowser(model.downloadUrl);
    }
  }

  Future<void> fallbackToBrowser(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

final modelDownloadServiceProvider = Provider((ref) => ModelDownloadService());
