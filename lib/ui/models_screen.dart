import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/model_registry.dart';
import '../services/model_catalog_service.dart';
import '../services/model_download_service.dart';
import '../services/model_import_service.dart';
import '../state/download_state.dart';
import '../services/compatibility_checker.dart';
import '../models/ai_model.dart';
import 'model_cards/available_model_card.dart';
import 'model_cards/installed_model_card.dart';
import 'model_settings_screen.dart';

class ModelsScreen extends ConsumerStatefulWidget {
  const ModelsScreen({super.key});

  @override
  ConsumerState<ModelsScreen> createState() => _ModelsScreenState();
}

class _ModelsScreenState extends ConsumerState<ModelsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Models'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Installed Models'),
            Tab(text: 'Available Models'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_upload),
            tooltip: 'Import Model',
            onPressed: () {
              ref.read(modelImportServiceProvider).importModel(ref);
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Model Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ModelSettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildInstalledModels(),
          _buildAvailableModels(),
        ],
      ),
    );
  }

  Widget _buildInstalledModels() {
    final registryState = ref.watch(modelRegistryProvider).maybeWhen(
          data: (data) => data,
          orElse: () => null,
        );
    final models = registryState?.models ?? const [];
    final activeModel = ref.watch(modelRegistryProvider.notifier).getActiveModel();
    final checker = ref.watch(compatibilityCheckerProvider);

    if (models.isEmpty) {
      return const Center(child: Text('No models installed.'));
    }

    return ListView.builder(
      itemCount: models.length,
      itemBuilder: (context, index) {
        final m = models[index];
        final isActive = activeModel?.id == m.id;
        final isCompatible = checker.checkLocalModel(m);
        final warningMsg = m.source == ModelSource.local ? checker.getWarningMessage(m.requiredRam ?? 0) : '';

        return InstalledModelCard(
          model: m,
          isActive: isActive,
          isCompatible: isCompatible,
          warningMessage: warningMsg,
          onActivate: () {
            ref.read(modelRegistryProvider.notifier).setActiveModel(m.id);
            setState(() {});
          },
          onDelete: () {
            ref.read(modelRegistryProvider.notifier).deleteModel(m.id);
          },
        );
      },
    );
  }

  Widget _buildAvailableModels() {
    final catalogAsync = ref.watch(catalogFutureProvider);
    final downloadState = ref.watch(downloadProvider);

    return catalogAsync.when(
      data: (catalog) {
        if (catalog.isEmpty) return const Center(child: Text('Catalog is empty'));
        return ListView.builder(
          itemCount: catalog.length,
          itemBuilder: (context, index) {
            final cm = catalog[index];
            final isThisDownloading = downloadState.isDownloading && downloadState.currentModelId == cm.id;

            return AvailableModelCard(
              model: cm,
              isDownloading: isThisDownloading,
              progress: downloadState.progress,
              onBrowser: () {
                ref.read(modelDownloadServiceProvider).fallbackToBrowser(cm.downloadUrl);
              },
              onDownload: () {
                ref.read(modelDownloadServiceProvider).downloadModel(cm, ref);
              },
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Error: $e')),
    );
  }
}
