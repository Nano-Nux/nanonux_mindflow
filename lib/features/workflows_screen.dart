import 'package:flutter/material.dart';

class WorkflowsScreen extends StatelessWidget {
  const WorkflowsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Workflows')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: const [
            Card(
              child: ListTile(
                leading: Icon(Icons.play_circle_outline),
                title: Text('Automation flows'),
                subtitle: Text('Triggers and actions'),
              ),
            ),
            SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: Icon(Icons.timeline),
                title: Text('Execution history'),
                subtitle: Text('Past runs and logs'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
