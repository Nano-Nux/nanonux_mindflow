import 'dart:convert';
import 'dart:math';

List<Map<String, dynamic>> topKSimilarFromJsonList(
    List<Map<String, dynamic>> entries,
    List<double> query,
    int k,
) {
  double dot(List<double> a, List<double> b) =>
      Iterable<int>.generate(min(a.length, b.length))
          .map((i) => a[i] * b[i])
          .reduce((v, e) => v + e);

  double norm(List<double> v) => sqrt(v.map((e) => e * e).reduce((a, b) => a + b));

  final queryNorm = norm(query);

  final scored = entries.map((entry) {
    final vectorJson = entry['vectorJson'] as String;
    final raw = json.decode(vectorJson) as List<dynamic>;
    final vector = raw.map((e) => (e as num).toDouble()).toList();

    final score = (queryNorm == 0 || norm(vector) == 0)
        ? 0.0
        : dot(query, vector) / (queryNorm * norm(vector));

    return {...entry, 'score': score};
  }).toList();

  scored.sort((a, b) => (b['score'] as double).compareTo(a['score'] as double));

  return scored.take(k).map((e) {
    final copy = Map<String, dynamic>.from(e);
    copy.remove('score');
    return copy;
  }).toList();
}
