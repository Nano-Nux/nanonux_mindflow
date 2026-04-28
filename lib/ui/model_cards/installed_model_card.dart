import 'package:flutter/material.dart';

import '../../models/ai_model.dart';

class InstalledModelCard extends StatelessWidget {
  const InstalledModelCard({
    super.key,
    required this.model,
    required this.isActive,
    required this.isCompatible,
    required this.warningMessage,
    required this.onActivate,
    required this.onDelete,
  });

  final AiModel model;
  final bool isActive;
  final bool isCompatible;
  final String warningMessage;
  final VoidCallback onActivate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: isCompatible ? null : Colors.red.shade50,
      child: ListTile(
        enabled: isCompatible,
        title: Row(
          children: [
            Text(model.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            if (!isCompatible)
              const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Icon(Icons.warning, color: Colors.red, size: 16),
              ),
          ],
        ),
        subtitle: Text(
          isCompatible
              ? 'Source: ${model.source.name.toUpperCase()}'
              : '$warningMessage\nSource: ${model.source.name.toUpperCase()}',
        ),
        trailing: isActive
            ? const Icon(Icons.check_circle, color: Colors.green)
            : IconButton(
                icon: const Icon(Icons.circle_outlined),
                tooltip: isCompatible ? 'Set Active' : 'Unsupported hardware',
                onPressed: isCompatible ? onActivate : null,
              ),
        onLongPress: onDelete,
      ),
    );
  }
}