import 'package:flutter/material.dart';

class ChatComposer extends StatelessWidget {
  final TextEditingController controller;
  final bool isAwaitingResponse;
  final bool speechReady;
  final bool isListening;
  final VoidCallback onSend;
  final VoidCallback onToggleVoiceInput;
  final Future<void> Function(String attachmentType) onPickAttachment;

  const ChatComposer({
    super.key,
    required this.controller,
    required this.isAwaitingResponse,
    required this.speechReady,
    required this.isListening,
    required this.onSend,
    required this.onToggleVoiceInput,
    required this.onPickAttachment,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.add_circle_outline),
              tooltip: 'Add attachment',
              onSelected: (value) => onPickAttachment(value),
              position: PopupMenuPosition.over,
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'image', child: Row(children: [Icon(Icons.image, size: 20), SizedBox(width: 8), Text('Image')])),
                PopupMenuItem(value: 'audio', child: Row(children: [Icon(Icons.mic, size: 20), SizedBox(width: 8), Text('Audio')])),
                PopupMenuItem(value: 'video', child: Row(children: [Icon(Icons.videocam, size: 20), SizedBox(width: 8), Text('Video')])),
                PopupMenuItem(value: 'file', child: Row(children: [Icon(Icons.attach_file, size: 20), SizedBox(width: 8), Text('File')])),
              ],
            ),
            const SizedBox(width: 4),
            SizedBox(
              height: 44,
              width: 44,
              child: IconButton.filledTonal(
                onPressed: speechReady ? onToggleVoiceInput : null,
                tooltip: isListening ? 'Stop voice input' : 'Voice input',
                icon: Icon(isListening ? Icons.mic : Icons.mic_none),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: const InputDecoration(
                  hintText: 'Type a message',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(24)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 44,
              width: 44,
              child: ElevatedButton(
                onPressed: isAwaitingResponse ? null : onSend,
                style: ElevatedButton.styleFrom(shape: const CircleBorder(), padding: EdgeInsets.zero),
                child: isAwaitingResponse
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
