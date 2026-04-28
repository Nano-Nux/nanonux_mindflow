import 'package:flutter/material.dart';

import '../../services/model_catalog_service.dart';

class AvailableModelCard extends StatelessWidget {
  const AvailableModelCard({
    super.key,
    required this.model,
    required this.isDownloading,
    required this.progress,
    required this.onBrowser,
    required this.onDownload,
  });

  final CatalogModel model;
  final bool isDownloading;
  final double progress;
  final VoidCallback onBrowser;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ExpansionTile(
        title: Text(model.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${model.sizeMB} MB • RAM: ${model.requiredRamMB} MB'),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(model.description),
                const SizedBox(height: 8),
                Text('Runtime: ${model.runtime}', style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Format: ${model.format}'),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 4,
                  children: model.tags
                      .map((tag) => Chip(label: Text(tag, style: const TextStyle(fontSize: 10))))
                      .toList(),
                ),
                const SizedBox(height: 12),
                if (isDownloading)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LinearProgressIndicator(value: progress),
                      const SizedBox(height: 8),
                      Text('${(progress * 100).toStringAsFixed(1)}% downloaded'),
                    ],
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        icon: const Icon(Icons.open_in_browser),
                        label: const Text('Browser'),
                        onPressed: onBrowser,
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.download),
                        label: const Text('Download'),
                        onPressed: onDownload,
                      ),
                    ],
                  )
              ],
            ),
          )
        ],
      ),
    );
  }
}