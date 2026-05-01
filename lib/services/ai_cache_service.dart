import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/analysis_result.dart';

/// TTL-backed SharedPreferences cache for AI payloads (analyze / practice / predict).
class AiCacheService {
  AiCacheService(this._prefs);

  final SharedPreferences _prefs;

  static const _prefix = 'ai_cache_v2_';

  static const Duration analyzeTtl = Duration(hours: 8);
  static const Duration practiceTtl = Duration(hours: 4);
  static const Duration predictTtl = Duration(hours: 24);

  String _slot(String kind, String digest) => '$_prefix${kind}_$digest';

  static String digest(String material) =>
      sha256.convert(utf8.encode(material)).toString();

  AnalysisResult? getAnalysis(String digest) {
    final raw = _prefs.getString(_slot('analyze', digest));
    return raw == null ? null : _unwrap(raw, AnalysisResult.fromJson);
  }

  Future<void> putAnalysis(String digest, AnalysisResult value) =>
      _put(_slot('analyze', digest), value.toJson(), analyzeTtl);

  String? getPractice(String digest) {
    final raw = _prefs.getString(_slot('practice', digest));
    final map = _decodeEnvelope(raw);
    return map?['markdown'] as String?;
  }

  Future<void> putPractice(String digest, String markdown) =>
      _put(_slot('practice', digest), {'markdown': markdown}, practiceTtl);

  List<String>? getPredict(String digest) {
    final raw = _prefs.getString(_slot('predict', digest));
    final map = _decodeEnvelope(raw);
    final list = map?['lines'];
    if (list is List) return list.map((e) => '$e').toList();
    return null;
  }

  Future<void> putPredict(String digest, List<String> lines) =>
      _put(_slot('predict', digest), {'lines': lines}, predictTtl);

  Future<void> clearAll() async {
    final keys = _prefs.getKeys().where((k) => k.startsWith(_prefix)).toList();
    for (final k in keys) {
      await _prefs.remove(k);
    }
  }

  Map<String, dynamic>? _decodeEnvelope(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return null;
    final exp = (decoded['exp'] as num?)?.toInt();
    if (exp == null || DateTime.now().millisecondsSinceEpoch > exp) return null;
    final payload = decoded['payload'];
    if (payload is Map) return Map<String, dynamic>.from(payload);
    return null;
  }

  T? _unwrap<T>(
    String raw,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final map = _decodeEnvelope(raw);
    return map == null ? null : fromJson(map);
  }

  Future<void> _put(String key, Map<String, dynamic> payload, Duration ttl) async {
    final exp = DateTime.now().add(ttl).millisecondsSinceEpoch;
    await _prefs.setString(
      key,
      jsonEncode({'exp': exp, 'payload': payload}),
    );
  }
}
