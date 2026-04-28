import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'message.dart';

@immutable
class ModelResponse {
  final MessageType type;
  final String content;
  final Map<String, dynamic> metadata;

  const ModelResponse({
    required this.type,
    required this.content,
    this.metadata = const {},
  });

  const ModelResponse.text(
    this.content, {
    this.metadata = const {},
  }) : type = MessageType.text;

  factory ModelResponse.fromRaw(String raw) {
    final trimmed = raw.trim();
    final candidateJson = _extractJsonCandidate(trimmed);
    if (candidateJson != null) {
      try {
        final decoded = Map<String, dynamic>.from(jsonDecode(candidateJson) as Map);
        final rawType = (decoded['type'] as String?)?.trim().toLowerCase();
        final type = _parseType(rawType);
        final content = decoded['content']?.toString() ?? '';
        final metadata = Map<String, dynamic>.from(decoded['metadata'] as Map? ?? const {});
        return ModelResponse(type: type, content: content, metadata: metadata);
      } catch (_) {
        // Fall back to raw text if the payload is not valid JSON.
      }
    }

    final mediaUrl = _extractMediaUrl(trimmed);
    if (mediaUrl != null) {
      final mediaType = _guessMediaType(mediaUrl);
      if (mediaType != null) {
        return ModelResponse(type: mediaType, content: mediaUrl);
      }
    }

    return ModelResponse.text(trimmed);
  }

  static String? _extractJsonCandidate(String raw) {
    if (raw.startsWith('{') && raw.endsWith('}')) {
      return raw;
    }

    final fencedMatch = RegExp(r'^```(?:json)?\s*([\s\S]*?)\s*```$', caseSensitive: false).firstMatch(raw);
    if (fencedMatch != null) {
      final inner = fencedMatch.group(1)?.trim();
      if (inner != null && inner.startsWith('{') && inner.endsWith('}')) {
        return inner;
      }
    }

    return null;
  }

  static String? _extractMediaUrl(String raw) {
    final markdownImage = RegExp(r'^!\[[^\]]*\]\(([^\)]+)\)$').firstMatch(raw);
    if (markdownImage != null) {
      return markdownImage.group(1)?.trim();
    }

    if (raw.startsWith('http://') || raw.startsWith('https://') || raw.startsWith('data:')) {
      return raw;
    }

    return null;
  }

  static MessageType? _guessMediaType(String value) {
    final lower = value.toLowerCase();
    if (lower.startsWith('data:image/')) {
      return MessageType.image;
    }
    if (lower.startsWith('data:audio/')) {
      return MessageType.audio;
    }
    if (lower.startsWith('data:video/')) {
      return MessageType.video;
    }
    if (lower.endsWith('.png') || lower.endsWith('.jpg') || lower.endsWith('.jpeg') || lower.endsWith('.webp') || lower.endsWith('.gif') || lower.endsWith('.bmp') || lower.endsWith('.svg')) {
      return MessageType.image;
    }
    if (lower.endsWith('.mp3') || lower.endsWith('.m4a') || lower.endsWith('.wav') || lower.endsWith('.ogg') || lower.endsWith('.flac')) {
      return MessageType.audio;
    }
    if (lower.endsWith('.mp4') || lower.endsWith('.mov') || lower.endsWith('.webm') || lower.endsWith('.mkv')) {
      return MessageType.video;
    }
    if (lower.endsWith('.pdf') || lower.endsWith('.txt') || lower.endsWith('.md') || lower.endsWith('.html') || lower.endsWith('.htm') || lower.endsWith('.json') || lower.endsWith('.dart') || lower.endsWith('.py') || lower.endsWith('.js') || lower.endsWith('.ts')) {
      return MessageType.file;
    }
    return null;
  }

  static MessageType _parseType(String? rawType) {
    switch (rawType) {
      case 'voice':
        return MessageType.voice;
      case 'image':
        return MessageType.image;
      case 'video':
        return MessageType.video;
      case 'audio':
        return MessageType.audio;
      case 'file':
        return MessageType.file;
      default:
        return MessageType.text;
    }
  }
}
