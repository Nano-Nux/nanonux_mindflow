import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_providers.dart';
import '../features/home_shell.dart';
import '../features/intro_screen.dart';
import '../ui/theme/app_theme.dart';

class MindFlowApp extends ConsumerStatefulWidget {
  const MindFlowApp({super.key});

  @override
  ConsumerState<MindFlowApp> createState() => _MindFlowAppState();
}

class _MindFlowAppState extends ConsumerState<MindFlowApp> {
  bool _showHome = false;

  void _finishIntro() {
    if (!mounted) return;
    setState(() {
      _showHome = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appName = ref.watch(appNameProvider);

    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: ThemeMode.system,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: _showHome
            ? HomeShell(
                key: const ValueKey('home-shell'),
                appName: appName,
              )
            : IntroScreen(
                key: const ValueKey('intro-screen'),
                appName: appName,
                onFinished: _finishIntro,
              ),
      ),
    );
  }
}
