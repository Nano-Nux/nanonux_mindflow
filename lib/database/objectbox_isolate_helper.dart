import 'package:nanonux_mindflow/objectbox.g.dart';
import 'objectbox_models.dart';

/// This helper is executed in a background isolate via `compute`.
/// It opens an ObjectBox store, reads chat messages up to `limit`,
/// returns a list of maps, and closes the store.
Future<List<Map<String, dynamic>>> fetchChatsIsolate(Map<String, dynamic> args) async {
  final limit = args['limit'] as int?;
  final store = await openStore();
  try {
    final chatBox = Box<ChatMessage>(store);
    final list = chatBox.getAll();
    final selected = (limit != null ? list.take(limit) : list).toList();
    final data = selected
        .map((e) => {
              'id': e.id,
              'role': e.role,
              'content': e.text,
              'timestamp': e.createdAt.toIso8601String(),
            })
        .toList();
    return data;
  } finally {
    store.close();
  }
}
