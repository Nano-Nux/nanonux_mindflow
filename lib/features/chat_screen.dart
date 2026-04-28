import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/message.dart';
import '../services/model_registry.dart';
import '../state/chat_state.dart';
import '../ui/design_tokens/colors.dart';
import 'chat/chat_message_bubble.dart';
import 'chat/chat_message_bubble_widget.dart';
import 'chat/voice_input_manager.dart';
import 'conversations_screen.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FlutterTts _tts = FlutterTts();
  final VoiceInputManager _voiceInputManager = VoiceInputManager();

  @override
  void initState() {
    super.initState();
    _voiceInputManager.initialize(onStateChanged: () {
      if (mounted) {
        setState(() {});
      }
    });
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.48);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _tts.stop();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final chatState = ref.read(chatProvider);
    if (chatState.isAwaitingResponse) return;

    ref.read(chatProvider.notifier).sendTextMessage(text);
    _controller.clear();
    _scrollToBottom();
  }

  Future<void> _toggleVoiceInput() async {
    await _voiceInputManager.toggle(
      onStateChanged: () {
        if (mounted) {
          setState(() {});
        }
      },
      onResult: (recognizedWords, finalResult) {
        if (!mounted) return;
        setState(() {
          _controller.text = recognizedWords;
          _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: _controller.text.length),
          );
        });

        if (finalResult && _controller.text.trim().isNotEmpty) {
          _send();
        }
      },
    );
  }

  Future<void> _speak(String text) async {
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> _openExternal(String value) async {
    final uri = value.startsWith('http://') || value.startsWith('https://')
        ? Uri.parse(value)
        : Uri.file(value);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _pickAttachment(String value) async {
    switch (value) {
      case 'image':
        final result = await FilePicker.platform.pickFiles(type: FileType.image);
        if (result != null && result.files.single.path != null) {
          ref.read(chatProvider.notifier).sendMediaMessage(MessageType.image, result.files.single.path!);
        }
        break;
      case 'audio':
        final result = await FilePicker.platform.pickFiles(type: FileType.audio);
        if (result != null && result.files.single.path != null) {
          ref.read(chatProvider.notifier).sendMediaMessage(MessageType.audio, result.files.single.path!);
        }
        break;
      case 'video':
        final result = await FilePicker.platform.pickFiles(type: FileType.video);
        if (result != null && result.files.single.path != null) {
          ref.read(chatProvider.notifier).sendMediaMessage(MessageType.video, result.files.single.path!);
        }
        break;
      case 'file':
        final result = await FilePicker.platform.pickFiles(type: FileType.any);
        if (result != null && result.files.single.path != null) {
          ref.read(chatProvider.notifier).sendMediaMessage(MessageType.file, result.files.single.path!);
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      endDrawer: isMobile ? const Drawer(child: ConversationsScreen()) : null,
      body: Row(
        children: [
          if (!isMobile) ...[
            const SizedBox(width: 260, child: ConversationsScreen()),
            const VerticalDivider(width: 1, thickness: 1),
          ],
          Expanded(child: _buildChatArea(context, isMobile)),
        ],
      ),
    );
  }

  Widget _buildChatArea(BuildContext context, bool isMobile) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final chatState = ref.watch(chatProvider);
    final messages = chatState.messages;
    final registryState = ref.watch(modelRegistryProvider).maybeWhen(
          data: (data) => data,
          orElse: () => null,
        );
    final models = registryState?.models ?? const [];
    final activeModel = ref.read(modelRegistryProvider.notifier).getActiveModel();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border(bottom: BorderSide(color: colorScheme.outlineVariant.withAlpha(50))),
          ),
          child: Row(
            children: [
              if (isMobile)
                Builder(
                  builder: (context) => IconButton(
                    icon: const Icon(Icons.menu_open),
                    onPressed: () => Scaffold.of(context).openEndDrawer(),
                  ),
                ),
              const Text('Model:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: activeModel?.id,
                    hint: const Text('Select Model'),
                    items: models
                        .map(
                          (model) => DropdownMenuItem<String>(
                            value: model.id,
                            child: Text(model.name, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        ref.read(modelRegistryProvider.notifier).setActiveModel(value);
                        setState(() {});
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: messages.isEmpty && !chatState.isAwaitingResponse
              ? Center(
                  child: Text(
                    'No messages yet',
                    style: textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface.withAlpha(150)),
                  ),
                )
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(12),
                  itemCount: messages.length + (chatState.isAwaitingResponse ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (chatState.isAwaitingResponse && index == messages.length) {
                      return _buildLoadingBubble(colorScheme, textTheme);
                    }

                    final message = messages[index];
                    return ChatMessageBubble(
                      message: message,
                      colorScheme: colorScheme,
                      textTheme: textTheme,
                      onSpeak: () => _speak(message.metadata?['voiceText']?.toString() ?? message.content),
                      onOpenExternal: _openExternal,
                    );
                  },
                ),
        ),
        ChatComposer(
          controller: _controller,
          isAwaitingResponse: chatState.isAwaitingResponse,
          speechReady: _voiceInputManager.speechReady,
          isListening: _voiceInputManager.isListening,
          onSend: _send,
          onToggleVoiceInput: _toggleVoiceInput,
          onPickAttachment: _pickAttachment,
        ),
      ],
    );
  }

  Widget _buildLoadingBubble(ColorScheme colorScheme, TextTheme textTheme) {
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(14),
              topRight: Radius.circular(14),
              bottomLeft: Radius.circular(4),
              bottomRight: Radius.circular(14),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow.withAlpha(8),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: colorScheme.primary),
              ),
              const SizedBox(width: 12),
              Text('Thinking…', style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface)),
            ],
          ),
        ),
      ),
    );
  }
}