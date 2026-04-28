import 'dart:convert';
import 'dart:io';
import 'package:sqlite3/sqlite3.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../models/conversation.dart';
import '../models/message.dart';

class ChatRepository {
  late final Database _db;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    final Directory dir = await getApplicationDocumentsDirectory();
    final String dbDir = p.join(dir.path, 'nanonux_mindflow');
    await Directory(dbDir).create(recursive: true);
    final String dbPath = p.join(dbDir, 'chat.db');

    _db = sqlite3.open(dbPath);
    _db.execute('PRAGMA foreign_keys = ON;');

    _db.execute('''
      CREATE TABLE IF NOT EXISTS conversations (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        lastMessagePreview TEXT,
        description TEXT
      )
    ''');

    _ensureConversationColumn('description', 'TEXT');

    _db.execute('''
      CREATE TABLE IF NOT EXISTS messages (
        id TEXT PRIMARY KEY,
        conversationId TEXT NOT NULL,
        role TEXT NOT NULL,
        type TEXT NOT NULL,
        content TEXT NOT NULL,
        metadata TEXT,
        timestamp TEXT NOT NULL,
        status TEXT NOT NULL,
        FOREIGN KEY (conversationId) REFERENCES conversations (id) ON DELETE CASCADE
      )
    ''');

    _initialized = true;
  }

  void _ensureConversationColumn(String columnName, String columnDefinition) {
    final result = _db.select('PRAGMA table_info(conversations)');
    final hasColumn = result.any((row) => row['name'] == columnName);
    if (!hasColumn) {
      _db.execute('ALTER TABLE conversations ADD COLUMN $columnName $columnDefinition');
    }
  }

  Future<void> createConversation(Conversation conversation) async {
    await init();
    final stmt = _db.prepare(
      'INSERT INTO conversations (id, title, createdAt, updatedAt, lastMessagePreview, description) VALUES (?, ?, ?, ?, ?, ?)',
    );
    stmt.execute([
      conversation.id,
      conversation.title,
      conversation.createdAt.toIso8601String(),
      conversation.updatedAt.toIso8601String(),
      conversation.lastMessagePreview,
      conversation.description,
    ]);
    stmt.close();
  }

  Future<List<Conversation>> getConversations() async {
    await init();
    final ResultSet results = _db.select(
      'SELECT * FROM conversations ORDER BY updatedAt DESC',
    );
    return results.map((row) {
      return Conversation(
        id: row['id'] as String,
        title: row['title'] as String,
        createdAt: DateTime.parse(row['createdAt'] as String),
        updatedAt: DateTime.parse(row['updatedAt'] as String),
        lastMessagePreview: row['lastMessagePreview'] as String?,
        description: row['description'] as String?,
      );
    }).toList();
  }

  Future<void> deleteConversation(String id) async {
    await init();
    final stmt = _db.prepare('DELETE FROM conversations WHERE id = ?');
    stmt.execute([id]);
    stmt.close();
  }

  Future<void> addMessage(Message message) async {
    await init();
    final stmt = _db.prepare(
      'INSERT INTO messages (id, conversationId, role, type, content, metadata, timestamp, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
    );
    stmt.execute([
      message.id,
      message.conversationId,
      message.role.name,
      message.type.name,
      message.content,
      message.metadata != null ? jsonEncode(message.metadata) : null,
      message.timestamp.toIso8601String(),
      message.status.name,
    ]);
    stmt.close();
  }

  Future<List<Message>> getMessages(String conversationId) async {
    await init();
    final stmt = _db.prepare(
      'SELECT * FROM messages WHERE conversationId = ? ORDER BY timestamp ASC',
    );
    final ResultSet results = stmt.select([conversationId]);
    stmt.close();
    return results.map((row) {
      return Message(
        id: row['id'] as String,
        conversationId: row['conversationId'] as String,
        role: MessageRole.values.firstWhere((e) => e.name == row['role']),
        type: MessageType.values.firstWhere((e) => e.name == row['type']),
        content: row['content'] as String,
        metadata: row['metadata'] != null
            ? jsonDecode(row['metadata'] as String) as Map<String, dynamic>
            : null,
        timestamp: DateTime.parse(row['timestamp'] as String),
        status: MessageStatus.values.firstWhere((e) => e.name == row['status']),
      );
    }).toList();
  }

  Future<void> deleteMessages(String conversationId) async {
    await init();
    final stmt = _db.prepare(
      'DELETE FROM messages WHERE conversationId = ?',
    );
    stmt.execute([conversationId]);
    stmt.close();
  }

  Future<void> updateConversationPreview(
    String conversationId,
    String preview,
    DateTime updatedAt,
  ) async {
    await init();
    final stmt = _db.prepare(
      'UPDATE conversations SET lastMessagePreview = ?, updatedAt = ? WHERE id = ?',
    );
    stmt.execute([preview, updatedAt.toIso8601String(), conversationId]);
    stmt.close();
  }
}
