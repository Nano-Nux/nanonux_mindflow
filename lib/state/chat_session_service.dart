import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../models/conversation.dart';
import '../models/message.dart';
import '../services/chat_repository.dart';

class ChatSessionService {
  ChatSessionService(this._repo) : _uuid = const Uuid();

  final ChatRepository _repo;
  final Uuid _uuid;

  Future<List<Conversation>> getConversations() => _repo.getConversations();

  Future<Conversation> createConversation({String? description}) async {
    final conversation = Conversation(
      id: _uuid.v4(),
      title: 'New Chat',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      description: description?.trim().isEmpty == true ? null : description?.trim(),
    );
    await _repo.createConversation(conversation);
    return conversation;
  }

  Future<List<Message>> getMessages(String conversationId) => _repo.getMessages(conversationId);

  Future<void> deleteConversation(String id) => _repo.deleteConversation(id);

  Future<void> addMessage(Message message) async {
    await _repo.addMessage(message);

    final preview = message.type == MessageType.text ? message.content : '[${message.type.name}]';
    await _repo.updateConversationPreview(message.conversationId, preview, DateTime.now());
  }

  Message createUserMediaMessage({
    required String conversationId,
    required MessageType type,
    required String path,
  }) {
    return Message(
      id: _uuid.v4(),
      conversationId: conversationId,
      role: MessageRole.user,
      type: type,
      content: path,
      metadata: {'fileName': p.basename(path)},
      timestamp: DateTime.now(),
      status: MessageStatus.success,
    );
  }
}