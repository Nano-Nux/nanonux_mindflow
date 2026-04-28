import 'package:flutter/material.dart';

class IntegrationsScreen extends StatelessWidget {
  const IntegrationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Integrations')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: const [
            Card(
              child: ListTile(
                leading: Icon(Icons.link),
                title: Text('Google services'),
                subtitle: Text('Drive, Calendar, Meet links'),
              ),
            ),
            SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: Icon(Icons.chat),
                title: Text('Messaging'),
                subtitle: Text('Email, Discord, Telegram'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
