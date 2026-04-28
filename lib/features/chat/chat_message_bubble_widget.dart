import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:path/path.dart' as p;

import '../../models/message.dart';
import '../../ui/design_tokens/colors.dart';

class ChatMessageBubble extends StatelessWidget {
  final Message message;
  final ColorScheme colorScheme;
  final TextTheme textTheme;
  final VoidCallback onSpeak;
  final void Function(String value) onOpenExternal;

  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.colorScheme,
    required this.textTheme,
    required this.onSpeak,
    required this.onOpenExternal,
  });

  @override
  Widget build(BuildContext context) {
    final isSent = message.role == MessageRole.user;
    final bg = isSent ? colorScheme.primary : colorScheme.surfaceContainerHighest;
    final textColor = isSent ? colorScheme.onPrimary : colorScheme.onSurface;

    return Align(
      alignment: isSent ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(14),
              topRight: const Radius.circular(14),
              bottomLeft: Radius.circular(isSent ? 14 : 4),
              bottomRight: Radius.circular(isSent ? 4 : 14),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow.withAlpha(8),
                blurRadius: 6,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBody(context, textColor),
              const SizedBox(height: 6),
              Text(
                message.timestamp.toLocal().toString().split('.')[0],
                style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurface.withAlpha(128)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, Color textColor) {
    if (message.type == MessageType.text) {
      final mediaWidget = _tryBuildInlineMedia(message.content, textColor);
      if (mediaWidget != null) {
        return mediaWidget;
      }

      final markdownData = _normalizeMessageText(message.content);
      return MarkdownBody(
        data: markdownData,
        selectable: true,
        styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
          p: textTheme.bodyMedium?.copyWith(color: textColor, height: 1.45),
          code: textTheme.bodyMedium?.copyWith(color: textColor, fontFamily: 'monospace'),
          codeblockDecoration: BoxDecoration(
            color: colorScheme.surface.withAlpha(110),
            borderRadius: BorderRadius.circular(12),
          ),
          blockquoteDecoration: BoxDecoration(
            color: colorScheme.surface.withAlpha(100),
            borderRadius: BorderRadius.circular(8),
            border: Border(left: BorderSide(color: colorScheme.primary, width: 3)),
          ),
          listBullet: textTheme.bodyMedium?.copyWith(color: textColor),
        ),
      );
    }

    if (message.type == MessageType.voice) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.graphic_eq, color: textColor),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              'Voice response',
              style: textTheme.bodyMedium?.copyWith(color: textColor, fontStyle: FontStyle.italic),
            ),
          ),
          IconButton(
            icon: Icon(Icons.play_arrow, color: textColor),
            onPressed: onSpeak,
          ),
        ],
      );
    }

    if (message.type == MessageType.image || message.type == MessageType.video || message.type == MessageType.audio || message.type == MessageType.file) {
      final mediaWidget = _buildMediaReferenceWidget(message.content, textColor);
      if (mediaWidget != null) {
        return mediaWidget;
      }
      return _buildAttachmentTile(_iconForType(message.type), _labelForType(message.type), message.content, textColor, onOpen: () => onOpenExternal(message.content));
    }

    return Text(message.content, style: textTheme.bodyMedium?.copyWith(color: textColor));
  }

  Widget? _tryBuildInlineMedia(String value, Color textColor) {
    final trimmed = value.trim();
    if (!_looksLikeSingleMediaValue(trimmed)) {
      return null;
    }

    final markdownImage = RegExp(r'^!\[[^\]]*\]\(([^\)]+)\)$').firstMatch(trimmed);
    if (markdownImage != null) {
      final extracted = markdownImage.group(1)?.trim();
      if (extracted != null) {
        return _buildMediaReferenceWidget(extracted, textColor);
      }
    }

    return _buildMediaReferenceWidget(trimmed, textColor);
  }

  Widget? _buildMediaReferenceWidget(String value, Color textColor) {
    if (value.startsWith('data:image/')) {
      final commaIndex = value.indexOf(',');
      if (commaIndex == -1) return null;
      try {
        final bytes = base64Decode(value.substring(commaIndex + 1));
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(bytes, fit: BoxFit.cover),
        );
      } catch (_) {
        return null;
      }
    }

    if (value.startsWith('http://') || value.startsWith('https://')) {
      return _buildNetworkMediaWidget(value, textColor);
    }

    if (!kIsWeb && File(value).existsSync()) {
      final lower = value.toLowerCase();
      if (_looksLikeImagePath(lower)) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(File(value), fit: BoxFit.cover),
        );
      }
      return _buildAttachmentTile(_iconForPath(lower), _labelForPath(lower), value, textColor, onOpen: () => onOpenExternal(value));
    }

    return null;
  }

  Widget _buildNetworkMediaWidget(String value, Color textColor) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        value,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildAttachmentTile(
            _iconForPath(value.toLowerCase()),
            _labelForPath(value.toLowerCase()),
            value,
            textColor,
            onOpen: () => onOpenExternal(value),
          );
        },
      ),
    );
  }

  Widget _buildAttachmentTile(
    IconData icon,
    String label,
    String value,
    Color textColor, {
    VoidCallback? onOpen,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: textColor),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            '$label: ${p.basename(value)}',
            style: textTheme.bodyMedium?.copyWith(color: textColor, fontStyle: FontStyle.italic),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (onOpen != null)
          IconButton(
            icon: Icon(Icons.open_in_new, color: textColor, size: 18),
            onPressed: onOpen,
          ),
      ],
    );
  }

  String _normalizeMessageText(String content) {
    final trimmed = content.trim();
    if (!_looksLikeHtml(trimmed)) return trimmed;

    var text = trimmed
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p>|</div>|</section>|</article>|</h[1-6]>', caseSensitive: false), '\n\n')
        .replaceAll(RegExp(r'<li>', caseSensitive: false), '- ')
        .replaceAll(RegExp(r'</li>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<(strong|b)>', caseSensitive: false), '**')
        .replaceAll(RegExp(r'</(strong|b)>', caseSensitive: false), '**')
        .replaceAll(RegExp(r'<(em|i)>', caseSensitive: false), '*')
        .replaceAll(RegExp(r'</(em|i)>', caseSensitive: false), '*')
        .replaceAll(RegExp(r'<code>', caseSensitive: false), '`')
        .replaceAll(RegExp(r'</code>', caseSensitive: false), '`');

    text = text.replaceAll(RegExp(r'<pre><code[^>]*>', caseSensitive: false), '```\n');
    text = text.replaceAll(RegExp(r'</code></pre>', caseSensitive: false), '\n```');
    text = text.replaceAll(RegExp(r'<[^>]+>'), '');
    return text.trim();
  }

  bool _looksLikeHtml(String content) {
    return RegExp(r'<\/?[a-zA-Z][^>]*>').hasMatch(content);
  }

  bool _looksLikeSingleMediaValue(String content) {
    if (content.contains('\n') || content.contains(' ')) {
      return false;
    }
    final lower = content.toLowerCase().trim();
    if (lower.startsWith('data:image/') || lower.startsWith('data:audio/') || lower.startsWith('data:video/')) {
      return true;
    }
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      return true;
    }
    if (!kIsWeb) {
      return File(content).existsSync();
    }
    return false;
  }

  bool _looksLikeImagePath(String lowerPath) {
    return RegExp(r'\.(png|jpe?g|webp|gif|bmp|svg)$', caseSensitive: false).hasMatch(lowerPath) || lowerPath.startsWith('data:image/');
  }

  IconData _iconForPath(String lowerPath) {
    if (_looksLikeImagePath(lowerPath)) return Icons.image;
    if (RegExp(r'\.(mp3|m4a|wav|ogg|flac)$', caseSensitive: false).hasMatch(lowerPath) || lowerPath.startsWith('data:audio/')) return Icons.mic;
    if (RegExp(r'\.(mp4|mov|webm|mkv)$', caseSensitive: false).hasMatch(lowerPath) || lowerPath.startsWith('data:video/')) return Icons.videocam;
    return Icons.attach_file;
  }

  String _labelForPath(String lowerPath) {
    if (_looksLikeImagePath(lowerPath)) return 'Image';
    if (RegExp(r'\.(mp3|m4a|wav|ogg|flac)$', caseSensitive: false).hasMatch(lowerPath) || lowerPath.startsWith('data:audio/')) return 'Audio';
    if (RegExp(r'\.(mp4|mov|webm|mkv)$', caseSensitive: false).hasMatch(lowerPath) || lowerPath.startsWith('data:video/')) return 'Video';
    return 'File';
  }

  IconData _iconForType(MessageType type) {
    switch (type) {
      case MessageType.image:
        return Icons.image;
      case MessageType.video:
        return Icons.videocam;
      case MessageType.audio:
      case MessageType.voice:
        return Icons.mic;
      case MessageType.file:
        return Icons.attach_file;
      case MessageType.text:
        return Icons.text_snippet;
    }
  }

  String _labelForType(MessageType type) {
    switch (type) {
      case MessageType.image:
        return 'Image';
      case MessageType.video:
        return 'Video';
      case MessageType.audio:
        return 'Audio';
      case MessageType.voice:
        return 'Voice note';
      case MessageType.file:
        return 'File';
      case MessageType.text:
        return 'Text';
    }
  }
}
