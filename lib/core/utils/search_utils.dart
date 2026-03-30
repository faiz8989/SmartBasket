import 'dart:math';

class SearchUtils {
  SearchUtils._();

  static int levenshteinDistance(String s, String t) {
    if (s.isEmpty) return t.length;
    if (t.isEmpty) return s.length;

    final v0 = List<int>.generate(t.length + 1, (i) => i);
    final v1 = List<int>.filled(t.length + 1, 0);

    for (var i = 0; i < s.length; i++) {
      v1[0] = i + 1;
      for (var j = 0; j < t.length; j++) {
        final cost = s[i] == t[j] ? 0 : 1;
        v1[j + 1] = [v1[j] + 1, v0[j + 1] + 1, v0[j] + cost].reduce(min);
      }
      v0.setAll(0, v1);
    }
    return v1[t.length];
  }

  static double fuzzyScore(String query, String target) {
    final q = query.toLowerCase().trim();
    final t = target.toLowerCase().trim();

    if (t == q) return 1.0;
    if (t.contains(q)) return 0.9;
    if (t.startsWith(q)) return 0.95;

    // Check if all query words appear in target
    final queryWords = q.split(RegExp(r'\s+'));
    final allWordsMatch = queryWords.every((w) => t.contains(w));
    if (allWordsMatch) return 0.8;

    // Levenshtein-based similarity
    final distance = levenshteinDistance(q, t);
    final maxLen = max(q.length, t.length);
    if (maxLen == 0) return 1.0;
    final similarity = 1.0 - (distance / maxLen);

    return similarity;
  }

  static List<T> fuzzySearch<T>(
    String query,
    List<T> items,
    String Function(T) getText, {
    double threshold = 0.3,
    int maxResults = 20,
  }) {
    if (query.trim().isEmpty) return [];

    final scored = <(T, double)>[];
    for (final item in items) {
      final text = getText(item);
      final score = fuzzyScore(query, text);
      if (score >= threshold) {
        scored.add((item, score));
      }
    }

    scored.sort((a, b) => b.$2.compareTo(a.$2));
    return scored.take(maxResults).map((e) => e.$1).toList();
  }
}
