import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: const [
            Card(
              child: ListTile(
                leading: Icon(Icons.person),
                title: Text('Account'),
                subtitle: Text('Manage sign-in and security'),
              ),
            ),
            SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: Icon(Icons.palette),
                title: Text('Appearance'),
                subtitle: Text('Theme, fonts, and colors'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
