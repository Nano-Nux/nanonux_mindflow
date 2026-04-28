---
name: Clean Default Flutter Project
description: >-
  Replace the default Flutter counter example with a minimal `MaterialApp`.
  Disable the debug banner and show a blank screen with the title
  "NanOnux MindFlow 🧪 TEST". Workspace-scoped prompt.
scope: workspace
---

Prompt:

You are a Flutter maintainer. Clean the default Flutter app by performing the
following in the existing project:

- Remove the counter example and related UI.
- Create a minimal `lib/main.dart` that uses `flutter_riverpod`'s `ProviderScope`.
- Use `MaterialApp` with `debugShowCheckedModeBanner: false`.
- Home should be a `Scaffold` with an `AppBar` whose title is
  "NanOnux MindFlow 🧪 TEST" and an otherwise blank body.

Output:

1. The exact file path modified: `lib/main.dart`.
2. The full new content for `lib/main.dart` (copy-paste ready).
3. Any additional notes about dependencies or manual steps.

Example invocation:

"Clean the default Flutter project: replace the counter example with a
blank titled screen 'NanOnux MindFlow 🧪 TEST' and disable debug banner."
