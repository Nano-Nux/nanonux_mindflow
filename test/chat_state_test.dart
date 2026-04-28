import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nanonux_mindflow/state/chat_state.dart';
import 'package:nanonux_mindflow/models/message.dart';

void main() {
  group('ChatStateProvider', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('initial state has no messages', () {
      final state = container.read(chatProvider);
      expect(state.messages, isEmpty);
    });

    test('initial state has no current conversation', () {
      final state = container.read(chatProvider);
      expect(state.currentConversationId, isNull);
    });

    test('MessageRole enum has expected values', () {
      expect(MessageRole.values, containsAll([MessageRole.user, MessageRole.assistant, MessageRole.system]));
    });

    test('MessageType enum has expected values', () {
      expect(MessageType.values, containsAll([MessageType.text, MessageType.image, MessageType.audio]));
    });
  });
}
