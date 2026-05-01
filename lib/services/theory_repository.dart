import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Loads bundled Markdown theory per subject from `assets/theory/theory.json`.
class TheoryRepository {
  TheoryRepository();

  Map<String, String>? _cache;

  Future<String> markdownFor(String subjectId) async {
    final all = await _loadAll();
    return all[subjectId]?.trim().isNotEmpty == true
        ? all[subjectId]!.trim()
        : '# Theory\n\n_No bundled content for this subject yet._';
  }

  Future<Map<String, String>> _loadAll() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/theory/theory.json');
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      _cache = {};
      return _cache!;
    }
    _cache = decoded.map((k, v) => MapEntry('$k', '$v'));
    return _cache!;
  }
}
