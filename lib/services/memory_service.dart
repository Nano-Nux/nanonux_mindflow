import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../objectbox.g.dart';
import '../models/memory_vector.dart';

class MemoryService {
  late final Store _store;
  late final Box<MemoryVector> _box;
  bool _isInit = false;

  Future<void> init() async {
    if (_isInit) return;
    final dir = await getApplicationDocumentsDirectory();
    final storePath = p.join(dir.path, 'nanonux_mindflow', 'memory_obx');
    
    if (Store.isOpen(storePath)) {
      _store = Store.attach(getObjectBoxModel(), storePath);
    } else {
      _store = await openStore(directory: storePath);
    }
    
    _box = _store.box<MemoryVector>();
    _isInit = true;
  }

  Future<void> storeMemory(String text, String conversationId, List<double> embedding) async {
    await init();
    final vector = MemoryVector(
      text: text,
      embedding: embedding,
      conversationId: conversationId,
      timestamp: DateTime.now(),
    );
    _box.put(vector);
  }

  Future<List<MemoryVector>> getMemories(String conversationId) async {
    await init();
    final query = _box.query(MemoryVector_.conversationId.equals(conversationId)).build();
    final results = query.find();
    query.close();
    return results;
  }

  Future<List<MemoryVector>> searchSimilar(List<double> queryEmbedding, {int limit = 5}) async {
    await init();
    // For Phase 2, we return recent memory. Vector search requires more manual logic
    // or ObjectBox nearestNeighbor (available in 4.x vector extensions). 
    final all = _box.getAll();
    all.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return all.take(limit).toList();
  }
}

final memoryServiceProvider = Provider((ref) {
  return MemoryService();
});
