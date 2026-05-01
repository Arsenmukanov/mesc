import '../models/ai_payload.dart';
import '../models/analysis_result.dart';
import '../models/subject.dart';
import 'ai_cache_service.dart';
import 'ai_service.dart';

/// TTL-backed caching on top of [AiService].
class CachedAiService {
  CachedAiService({required AiService remote, required AiCacheService cache})
      : _remote = remote,
        _cache = cache;

  final AiService _remote;
  final AiCacheService _cache;

  String _analyzeKey(Subject subject, String text) =>
      AiCacheService.digest('analyze|${subject.id}|${text.trim()}');

  String _practiceKey(Subject subject, List<String> weak, String difficulty) {
    final sorted = [...weak]..sort();
    return AiCacheService.digest(
      'practice|${subject.id}|$difficulty|${sorted.join('\u241e')}',
    );
  }

  String _predictKey(Subject subject) =>
      AiCacheService.digest('predict|${subject.id}|v1');

  Future<AiPayload<AnalysisResult>> analyzeAnswer(String text, Subject subject) async {
    final key = _analyzeKey(subject, text);
    final hit = _cache.getAnalysis(key);
    if (hit != null) {
      return AiPayload(
        value: hit.copyWith(fromCache: true),
        fromCache: true,
      );
    }

    final fresh = await _remote.analyzeAnswer(text, subject);
    await _cache.putAnalysis(key, fresh.copyWith(fromCache: false));
    return AiPayload(value: fresh, fromCache: false);
  }

  Future<AiPayload<String>> generatePractice({
    required Subject subject,
    required List<String> weakTopics,
    String difficulty = 'medium',
    bool forceRefresh = false,
  }) async {
    final key = _practiceKey(subject, weakTopics, difficulty);
    if (!forceRefresh) {
      final hit = _cache.getPractice(key);
      if (hit != null && hit.isNotEmpty) {
        return AiPayload(value: hit, fromCache: true);
      }
    }

    final markdown = await _remote.generatePractice(
      subject: subject,
      weakTopics: weakTopics,
      difficulty: difficulty,
    );
    await _cache.putPractice(key, markdown);
    return AiPayload(value: markdown, fromCache: false);
  }

  Future<AiPayload<List<String>>> predictExam(
    Subject subject, {
    bool forceRefresh = false,
  }) async {
    final key = _predictKey(subject);
    if (!forceRefresh) {
      final hit = _cache.getPredict(key);
      if (hit != null && hit.isNotEmpty) {
        return AiPayload(value: hit, fromCache: true);
      }
    }

    final lines = await _remote.predictExam(subject);
    await _cache.putPredict(key, lines);
    return AiPayload(value: lines, fromCache: false);
  }
}
