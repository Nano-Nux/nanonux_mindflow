import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nanonux_mindflow/app/mindflow_app.dart';

void main() {
  testWidgets('shows the intro screen on startup', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MindFlowApp()));

    expect(find.text('NanOnux MindFlow'), findsOneWidget);
    expect(find.text('Preparing models, state, and workspace…'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });
}
