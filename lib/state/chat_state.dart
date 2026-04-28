import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/conversation.dart';
import '../models/message.dart';
import '../services/chat_repository.dart';
import '../services/model_registry.dart';
import '../services/model_executor.dart';
import 'chat_session_service.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository();
});

final chatSessionServiceProvider = Provider<ChatSessionService>((ref) {
  return ChatSessionService(ref.read(chatRepositoryProvider));
});

@immutable
class ChatState {
  final String? currentConversationId;
  final List<Conversation> conversations;
  final List<Message> messages;
  final bool isAwaitingResponse;

  const ChatState({
    this.currentConversationId,
    this.conversations = const [],
    this.messages = const [],
    this.isAwaitingResponse = false,
  });

  ChatState copyWith({
    String? currentConversationId,
    List<Conversation>? conversations,
    List<Message>? messages,
    bool? isAwaitingResponse,
  }) {
    return ChatState(
      currentConversationId: currentConversationId ?? this.currentConversationId,
      conversations: conversations ?? this.conversations,
      messages: messages ?? this.messages,
      isAwaitingResponse: isAwaitingResponse ?? this.isAwaitingResponse,
    );
  }
}

class ChatNotifier extends Notifier<ChatState> {
  static const _uuid = Uuid();
  late ChatSessionService _sessionService;

  @override
  ChatState build() {
    _sessionService = ref.read(chatSessionServiceProvider);
    _loadConversations();
    return const ChatState();
  }

  Future<void> _loadConversations() async {
    final convs = await _sessionService.getConversations();
    state = state.copyWith(conversations: convs);
    if (convs.isNotEmpty && state.currentConversationId == null) {
      switchConversation(convs.first.id);
    }
  }

  Future<void> createNewConversation({String? description}) async {
    final newConv = await _sessionService.createConversation(description: description);
    final convs = await _sessionService.getConversations();
    state = state.copyWith(
      conversations: convs,
      currentConversationId: newConv.id,
      messages: [],
    );
  }

  Future<void> switchConversation(String id) async {
    state = state.copyWith(currentConversationId: id);
    await loadMessages(id);
  }

  Future<void> loadMessages(String conversationId) async {
    final msgs = await _sessionService.getMessages(conversationId);
    state = state.copyWith(messages: msgs, currentConversationId: conversationId);
  }
  
  Future<void> deleteConversation(String id) async {
    await _sessionService.deleteConversation(id);
    final convs = await _sessionService.getConversations();
    if (state.currentConversationId == id) {
      state = state.copyWith(
        conversations: convs,
        currentConversationId: convs.isNotEmpty ? convs.first.id : null,
        messages: [],
      );
      if (convs.isNotEmpty) {
        await loadMessages(convs.first.id);
      }
    } else {
      state = state.copyWith(conversations: convs);
    }
  }

  Future<void> addMessage(Message message) async {
    await _sessionService.addMessage(message);

    final msgs = await _sessionService.getMessages(message.conversationId);
    final convs = await _sessionService.getConversations();
    
    if (state.currentConversationId == message.conversationId) {
      state = state.copyWith(messages: msgs, conversations: convs);
    } else {
      state = state.copyWith(conversations: convs);
    }
  }

  Future<void> sendTextMessage(String text) async {
    if (state.currentConversationId == null) {
      await createNewConversation();
    }

    state = state.copyWith(isAwaitingResponse: true);
    
    final id = _uuid.v4();
    final userMsg = Message(
      id: id,
      conversationId: state.currentConversationId!,
      role: MessageRole.user,
      type: MessageType.text,
      content: text,
      timestamp: DateTime.now(),
      status: MessageStatus.success,
    );
    
    try {
      // 2. save SQLite
      await addMessage(userMsg);

      // 3. store memory
      try {
        // Memory service requires embedding, wait for later
      } catch (_) {}

      final activeModel = ref.read(modelRegistryProvider.notifier).getActiveModel();
      if (activeModel != null) {
        // 4. call ModelExecutor
        final executor = ref.read(modelExecutorProvider);
        final dbMsgs = await _sessionService.getMessages(state.currentConversationId!);

        // 5. receive response
        final response = await executor.execute(activeModel, dbMsgs);

        // 6. save response
        final aiMsg = Message(
          id: _uuid.v4(),
          conversationId: state.currentConversationId!,
          role: MessageRole.assistant,
          type: response.type,
          content: response.content,
          metadata: response.metadata.isEmpty ? null : response.metadata,
          timestamp: DateTime.now(),
          status: MessageStatus.success,
        );
        await addMessage(aiMsg);
      }
    } catch (e) {
      final errorMsg = Message(
        id: _uuid.v4(),
        conversationId: state.currentConversationId!,
        role: MessageRole.system,
        type: MessageType.text,
        content: 'Error: $e',
        timestamp: DateTime.now(),
        status: MessageStatus.error,
      );
      await addMessage(errorMsg);
    } finally {
      state = state.copyWith(isAwaitingResponse: false);
    }
  }

  Future<void> sendMediaMessage(MessageType type, String path) async {
    if (state.currentConversationId == null) {
      await createNewConversation();
    }

    final msg = _sessionService.createUserMediaMessage(
      conversationId: state.currentConversationId!,
      type: type,
      path: path,
    );

    await addMessage(msg);
  }
}

final chatProvider = NotifierProvider<ChatNotifier, ChatState>(ChatNotifier.new);
