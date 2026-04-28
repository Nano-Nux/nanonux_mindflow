import 'package:freezed_annotation/freezed_annotation.dart';

part 'message.freezed.dart';
part 'message.g.dart';

enum MessageRole { user, assistant, system }
enum MessageType { text, image, audio, video, file, voice }
enum MessageStatus { sending, success, error }

@freezed
abstract class Message with _$Message {
  const factory Message({
    required String id,
    required String conversationId,
    required MessageRole role,
    required MessageType type,
    required String content,
    Map<String, dynamic>? metadata,
    required DateTime timestamp,
    required MessageStatus status,
  }) = _Message;

  factory Message.fromJson(Map<String, dynamic> json) => _$MessageFromJson(json);
}
