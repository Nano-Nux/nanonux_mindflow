import 'package:flutter_test/flutter_test.dart';
import 'package:nanonux_mindflow/database/embedding_utils.dart';

void main() {
  test('topKSimilarFromJsonList returns highest similarity first', () {
    // Three vectors: v1 aligned with query, v2 opposite, v3 orthogonal
      final v1 = [1.0, 0.0, 0.0];
    final entries = [
      {'id': 1, 'vectorJson': '[1,0,0]', 'metadata': 'v1'},
      {'id': 2, 'vectorJson': '[-1,0,0]', 'metadata': 'v2'},
      {'id': 3, 'vectorJson': '[0,1,0]', 'metadata': 'v3'},
    ];

    final res = topKSimilarFromJsonList(entries, v1, 3);
    expect(res.length, 3);
    // Highest score should be v1 (id 1), then v3 (id 3) with score 0, then v2 (-1)
    expect(res[0]['id'], 1);
    // v3 and v2: v3 has cosine 0, v2 has -1 so ordering is v3 then v2
    expect(res[1]['id'], 3);
    expect(res[2]['id'], 2);
  });
}
