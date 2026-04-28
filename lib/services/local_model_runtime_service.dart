class LocalModelRuntimeService {
  static String suggestRuntime({String? fileName, String? extension, String? explicitRuntime}) {
    final normalizedExplicit = _normalize(explicitRuntime);
    if (normalizedExplicit != null) {
      return normalizedExplicit;
    }

    final lowerName = (fileName ?? '').toLowerCase();
    final lowerExt = (extension ?? '').toLowerCase().replaceFirst('.', '');

    if (lowerExt == 'gguf' || lowerExt == 'bin' || lowerName.contains('.gguf') || lowerName.contains('.bin')) {
      return 'llama_cpp';
    }

    if (lowerName.contains('mlc') || lowerExt == 'mlc') {
      return 'mlc';
    }

    if (lowerName.contains('mediapipe') || lowerName.contains('tiny') || lowerName.contains('edge')) {
      return 'mediapipe';
    }

    return 'llama_cpp';
  }

  static String recommendationText({String? runtime, String? fileName}) {
    final resolved = suggestRuntime(fileName: fileName, explicitRuntime: runtime);
    switch (resolved) {
      case 'llama_cpp':
        return 'Recommended runtime: llama.cpp. Best fit for GGUF/BIN models and the safest default for local execution.';
      case 'mlc':
        return 'Recommended runtime: MLC. Good for optimized mobile/local packages when you have a compiled model.';
      case 'mediapipe':
        return 'Recommended runtime: MediaPipe. Best for lightweight on-device or edge-style models.';
      default:
        return 'Recommended runtime: llama.cpp.';
    }
  }

  static String? _normalize(String? runtime) {
    if (runtime == null || runtime.isEmpty) return null;
    switch (runtime.toLowerCase()) {
      case 'llama.cpp':
      case 'llama_cpp':
      case 'llama-cpp':
        return 'llama_cpp';
      case 'mlc':
        return 'mlc';
      case 'mediapipe':
      case 'media_pipe':
        return 'mediapipe';
      default:
        return runtime;
    }
  }
}