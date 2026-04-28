import 'package:flutter/material.dart';

import '../features/chat_screen.dart';
import '../features/integrations_screen.dart';
import '../features/settings_screen.dart';
import '../features/workflows_screen.dart';
import '../ui/models_screen.dart';

class HomeShell extends StatefulWidget {
  final String appName;

  const HomeShell({super.key, required this.appName});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  static const List<_HomeSection> _sections = <_HomeSection>[
    _HomeSection(
      label: 'Chat',
      icon: Icons.chat_bubble_outline,
      selectedIcon: Icons.chat_bubble,
      screen: ChatScreen(),
    ),
    _HomeSection(
      label: 'Models',
      icon: Icons.memory_outlined,
      selectedIcon: Icons.memory,
      screen: ModelsScreen(),
    ),
    _HomeSection(
      label: 'Workflows',
      icon: Icons.autorenew_outlined,
      selectedIcon: Icons.autorenew,
      screen: WorkflowsScreen(),
    ),
    _HomeSection(
      label: 'Integrations',
      icon: Icons.link_outlined,
      selectedIcon: Icons.link,
      screen: IntegrationsScreen(),
    ),
    _HomeSection(
      label: 'Settings',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
      screen: SettingsScreen(),
    ),
  ];

  void _setIndex(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final currentSection = _sections[_selectedIndex];

    if (!isMobile) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.appName),
        ),
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _setIndex,
              labelType: NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'MindFlow',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              destinations: _sections
                  .map(
                    (section) => NavigationRailDestination(
                      icon: Icon(section.icon),
                      selectedIcon: Icon(section.selectedIcon),
                      label: Text(section.label),
                    ),
                  )
                  .toList(),
            ),
            const VerticalDivider(thickness: 1, width: 1),
            Expanded(child: IndexedStack(index: _selectedIndex, children: _sections.map((section) => section.screen).toList())),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(currentSection.label),
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(context).colorScheme.secondary,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 30),
                      const SizedBox(height: 16),
                      Text(
                        widget.appName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Unified AI workspace',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  itemCount: _sections.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 4),
                  itemBuilder: (context, index) {
                    final section = _sections[index];
                    return ListTile(
                      leading: Icon(section.icon),
                      title: Text(section.label),
                      selected: _selectedIndex == index,
                      selectedTileColor: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.45),
                      onTap: () {
                        Navigator.pop(context);
                        _setIndex(index);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: IndexedStack(index: _selectedIndex, children: _sections.map((section) => section.screen).toList()),
    );
  }
}

class _HomeSection {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget screen;

  const _HomeSection({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.screen,
  });
}
