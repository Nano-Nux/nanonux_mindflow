import 'dart:convert';
import 'dart:io';

import '../models/message.dart';

String attachmentLabelFor(Message message) {
  final fileName = (message.metadata?['fileName'] as String?) ?? _fallbackFileName(message.content);
  switch (message.type) {
    case MessageType.image:
      return 'Image attachment: $fileName';
    case MessageType.video:
      return 'Video attachment: $fileName';
    case MessageType.audio:
      return 'Audio attachment: $fileName';
    case MessageType.voice:
      return 'Voice note attachment: $fileName';
    case MessageType.file:
      return 'File attachment: $fileName';
    case MessageType.text:
      return message.content;
  }
}

String _fallbackFileName(String content) {
  try {
    return Uri.parse(content).pathSegments.isNotEmpty ? Uri.parse(content).pathSegments.last : content.split(RegExp(r'[/\\]')).last;
  } catch (_) {
    return content.split(RegExp(r'[/\\]')).last;
  }
}

String? guessMimeType(String path) {
  final lower = path.toLowerCase();
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
  if (lower.endsWith('.webp')) return 'image/webp';
  if (lower.endsWith('.gif')) return 'image/gif';
  if (lower.endsWith('.mp4')) return 'video/mp4';
  if (lower.endsWith('.mov')) return 'video/quicktime';
  if (lower.endsWith('.webm')) return 'video/webm';
  if (lower.endsWith('.mp3')) return 'audio/mpeg';
  if (lower.endsWith('.m4a')) return 'audio/mp4';
  if (lower.endsWith('.wav')) return 'audio/wav';
  if (lower.endsWith('.ogg')) return 'audio/ogg';
  if (lower.endsWith('.pdf')) return 'application/pdf';
  if (lower.endsWith('.txt')) return 'text/plain';
  if (lower.endsWith('.md')) return 'text/markdown';
  if (lower.endsWith('.html') || lower.endsWith('.htm')) return 'text/html';
  if (lower.endsWith('.json')) return 'application/json';
  if (lower.endsWith('.dart')) return 'text/x-dart';
  if (lower.endsWith('.py')) return 'text/x-python';
  if (lower.endsWith('.js')) return 'text/javascript';
  if (lower.endsWith('.ts')) return 'text/typescript';
  return null;
}

String? fileToDataUri(String path) {
  final file = File(path);
  if (!file.existsSync()) {
    return null;
  }

  final mimeType = guessMimeType(path);
  if (mimeType == null) {
    return null;
  }

  final bytes = file.readAsBytesSync();
  return 'data:$mimeType;base64,${base64Encode(bytes)}';
}

bool isImagePath(String path) {
  final lower = path.toLowerCase();
  return lower.endsWith('.png') || lower.endsWith('.jpg') || lower.endsWith('.jpeg') || lower.endsWith('.webp') || lower.endsWith('.gif');
}
