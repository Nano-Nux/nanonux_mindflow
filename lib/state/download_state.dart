import 'package:flutter_riverpod/flutter_riverpod.dart';

class DownloadState {
  final bool isDownloading;
  final double progress;
  final String? currentModelId;

  DownloadState({
    this.isDownloading = false,
    this.progress = 0.0,
    this.currentModelId,
  });

  DownloadState copyWith({
    bool? isDownloading,
    double? progress,
    String? currentModelId,
  }) {
    return DownloadState(
      isDownloading: isDownloading ?? this.isDownloading,
      progress: progress ?? this.progress,
      currentModelId: currentModelId ?? this.currentModelId,
    );
  }
}

class DownloadNotifier extends Notifier<DownloadState> {
  @override
  DownloadState build() => DownloadState();

  void startDownload(String modelId) {
    state = state.copyWith(isDownloading: true, progress: 0.0, currentModelId: modelId);
  }

  void updateProgress(double progress) {
    state = state.copyWith(progress: progress);
  }

  void finishDownload() {
    state = state.copyWith(isDownloading: false, progress: 1.0, currentModelId: null);
  }

  void errorDownload() {
    state = state.copyWith(isDownloading: false, progress: 0.0, currentModelId: null);
  }
}

final downloadProvider = NotifierProvider<DownloadNotifier, DownloadState>(DownloadNotifier.new);
