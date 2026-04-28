---
name: Create Flutter App - nanonux_mindflow
description: >-
  Scaffold a Flutter application named `nanonux_mindflow` with target platforms
  Android, Windows, Linux, Web, iOS, and macOS, using Riverpod for state
  management. Produce the exact `flutter` commands, `pubspec.yaml` edits,
  recommended packages, and a minimal starter app structure (main.dart,
  sample provider, README). Workspace-scoped.
scope: workspace
---

Prompt:

You are an expert Flutter engineer. Create a new Flutter project named
`nanonux_mindflow` with these requirements:

- Platforms to enable: Android, Windows, Linux, Web, iOS, macOS.
- Use Riverpod (hooks_riverpod or riverpod — prefer `flutter_riverpod`) for
  state management and include a small example provider and usage in
  `lib/main.dart`.
- Show the exact `flutter create` commands and any required platform enable
  commands (e.g., enabling desktop/web if needed).
- Update `pubspec.yaml` with Riverpod and any recommended dev packages, and
  show the exact dependency lines to add.
- Create a minimal `lib/main.dart` that:
  - Initializes Riverpod (`ProviderScope`).
  - Contains a simple counter or sample state using a Riverpod provider.
  - Includes platform-adaptive scaffold (basic).
- Include a short `README.md` snippet with run and build commands per platform.
- If any platform (e.g., iOS/macOS) may require manual steps on the host
  machine, list them clearly under "Host prerequisites".

Output format:

1. Exact shell commands to run (copy-paste).
2. `pubspec.yaml` diff or lines to add.
3. Full content for `lib/main.dart` (runnable minimal app).
4. Small `README.md` snippet with platform run/build commands.
5. Notes about host prerequisites (Xcode, Android SDK, Visual Studio).

Example invocation (agent to user):

"Create the Flutter app `nanonux_mindflow` for Android, Windows, Linux,
Web, iOS, and macOS, using `flutter_riverpod` for state management. Provide
copy-paste commands, updated `pubspec.yaml` entries, `lib/main.dart`, and a
README with run/build steps."
