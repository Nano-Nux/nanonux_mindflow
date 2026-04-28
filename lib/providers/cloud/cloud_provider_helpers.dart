import 'dart:convert';
import 'dart:io';

import '../../models/message.dart';
import '../provider_message_utils.dart';

class AnthropicMessagePayload {
  final String? systemPrompt;
  final List<Map<String, dynamic>> messages;

  const AnthropicMessagePayload({required this.systemPrompt, required this.messages});
}

class CloudProviderHelpers {
  static List<Map<String, dynamic>> buildOpenAiCompatibleMessages(List<Message> messages) {
    return messages.map((message) {
      if (message.type == MessageType.text) {
        return {
          'role': message.role.name,
          'content': message.content,
        };
      }

      final imageDataUri = isImagePath(message.content) ? fileToDataUri(message.content) : null;
      if (message.role == MessageRole.user && imageDataUri != null) {
        return {
          'role': 'user',
          'content': [
            {
              'type': 'text',
              'text': attachmentLabelFor(message),
            },
            {
              'type': 'image_url',
              'image_url': {
                'url': imageDataUri,
              },
            },
          ],
        };
      }

      return {
        'role': message.role.name,
        'content': attachmentLabelFor(message),
      };
    }).toList();
  }

  static List<Map<String, dynamic>> buildGeminiContents(List<Message> messages) {
    return messages.map((message) {
      final parts = <Map<String, dynamic>>[];

      if (message.type == MessageType.text) {
        parts.add({'text': message.content});
      } else {
        final imageDataUri = isImagePath(message.content) ? fileToDataUri(message.content) : null;
        if (message.role == MessageRole.user && imageDataUri != null) {
          final file = File(message.content);
          final mimeType = guessMimeType(message.content) ?? 'image/png';
          parts.add({'text': attachmentLabelFor(message)});
          parts.add({
            'inlineData': {
              'mimeType': mimeType,
              'data': base64Encode(file.readAsBytesSync()),
            },
          });
        } else {
          parts.add({'text': attachmentLabelFor(message)});
        }
      }

      return {
        'role': message.role == MessageRole.user ? 'user' : 'model',
        'parts': parts,
      };
    }).toList();
  }

  static AnthropicMessagePayload buildAnthropicMessages(List<Message> messages) {
    String? systemPrompt;
    final payloadMessages = <Map<String, dynamic>>[];

    for (final message in messages) {
      if (message.role == MessageRole.system) {
        systemPrompt = message.content;
        continue;
      }

      if (message.type == MessageType.text) {
        payloadMessages.add({
          'role': message.role.name,
          'content': message.content,
        });
        continue;
      }

      final imageDataUri = isImagePath(message.content) ? fileToDataUri(message.content) : null;
      if (message.role == MessageRole.user && imageDataUri != null) {
        payloadMessages.add({
          'role': 'user',
          'content': [
            {'type': 'text', 'text': attachmentLabelFor(message)},
            {
              'type': 'image',
              'source': {
                'type': 'base64',
                'media_type': guessMimeType(message.content) ?? 'image/png',
                'data': imageDataUri.split(',').last,
              }
            },
          ],
        });
      } else {
        payloadMessages.add({
          'role': message.role.name,
          'content': attachmentLabelFor(message),
        });
      }
    }

    return AnthropicMessagePayload(systemPrompt: systemPrompt, messages: payloadMessages);
  }
}