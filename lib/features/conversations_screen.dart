import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/chat_state.dart';
import 'chat/create_chat_sheet.dart';

class ConversationsScreen extends ConsumerWidget {
  const ConversationsScreen({super.key});

  Future<void> _openCreateChatSheet(BuildContext context, WidgetRef ref) async {
    final isMobile = MediaQuery.of(context).size.width < 800;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Align(
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: isMobile ? 0.75 : 0.68,
            widthFactor: isMobile ? 1.0 : 0.56,
            child: CreateChatSheet(
              onCreate: (description) async {
                await ref.read(chatProvider.notifier).createNewConversation(description: description);
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chatProvider);
    final notifier = ref.read(chatProvider.notifier);
    final cs = Theme.of(context).colorScheme;

    return ColoredBox(
      color: cs.surface,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Chats',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _openCreateChatSheet(context, ref),
                  icon: const Icon(Icons.add_comment_outlined, size: 18),
                  label: const Text('Create New Chat'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: state.conversations.isEmpty
                ? const Center(child: Text('No conversations'))
                : ListView.builder(
                    itemCount: state.conversations.length,
                    itemBuilder: (context, index) {
                      final conv = state.conversations[index];
                      final isSelected = conv.id == state.currentConversationId;

                      return ListTile(
                        selected: isSelected,
                        selectedTileColor: cs.primaryContainer,
                        selectedColor: cs.onPrimaryContainer,
                        title: Text(
                          conv.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        subtitle: Text(
                          conv.description?.isNotEmpty == true
                              ? conv.description!
                              : conv.lastMessagePreview ?? 'No messages yet',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: cs.onSurface.withAlpha(150)),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          tooltip: 'Delete Chat',
                          onPressed: () => notifier.deleteConversation(conv.id),
                        ),
                        onTap: () {
                          notifier.switchConversation(conv.id);
                          if (Scaffold.maybeOf(context)?.hasEndDrawer ?? false) {
                            Scaffold.of(context).closeEndDrawer();
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
