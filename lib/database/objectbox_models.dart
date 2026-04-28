import 'package:objectbox/objectbox.dart';

@Entity()
class ChatMessage {
  ChatMessage({this.id = 0, required this.role, required this.text, DateTime? createdAt})
      : createdAt = createdAt ?? DateTime.now();

  @Id()
  int id;

  String role;

  String text;

  DateTime createdAt;
}


@Entity()
class EmbeddingEntity {
  int id;
  /// Embedding vector stored as JSON string for simplicity.
  String vectorJson;
  String metadata;

  EmbeddingEntity({this.id = 0, required this.vectorJson, this.metadata = ''});
}

@Entity()
class AiMemory {
  int id;
  String key;
  String valueJson;
  DateTime updatedAt;

  AiMemory({this.id = 0, required this.key, required this.valueJson, DateTime? updatedAt})
      : updatedAt = updatedAt ?? DateTime.now();
}
