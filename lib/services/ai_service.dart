import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/analysis_result.dart';
import '../models/subject.dart';
import '../utils/constants.dart';
import '../utils/exam_topics.dart';

/// Calls OpenAI Chat Completions when `OPENAI_API_KEY` is set; otherwise returns deterministic mocks.
///
/// Example prompts sent to the model (system + user) are documented on each public method.
class AiService {
  AiService({http.Client? httpClient}) : _client = httpClient ?? http.Client();

  final http.Client _client;

  static const _openAiUrl = 'https://api.openai.com/v1/chat/completions';

  bool get _useLiveApi => kOpenAiApiKey.isNotEmpty;

  /// Free-form analysis for “Check work”: score (A/B/C), bullet mistakes, improved answer.
  ///
  /// **Example system prompt:** grading rubric JSON-only reply — see [_analyzeSystemPrompt].
  /// **Example user prompt:** subject name + student answer block.
  Future<AnalysisResult> analyzeAnswer(String text, Subject subject) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Answer text is empty.');
    }

    if (!_useLiveApi) {
      return _mockAnalyze(trimmed, subject);
    }

    final system = _analyzeSystemPrompt(subject.name);
    final user =
        'Subject: ${subject.name}\nStudent answer:\n"""\n${_truncate(trimmed, 6000)}\n"""';

    final raw = await _chatCompletionText(
      model: kOpenAiModel,
      temperature: 0.35,
      messages: [
        {'role': 'system', 'content': system},
        {'role': 'user', 'content': user},
      ],
    );

    return _parseAnalysis(raw, fallbackRaw: raw);
  }

  /// Adaptive practice tailored to weak topics/mistakes stored locally.
  ///
  /// **Example system prompt:** “You are an experienced MESC tutor…” (Markdown drills).
  /// **Example user prompt:** bullet weak areas + difficulty hint.
  Future<String> generatePractice({
    required Subject subject,
    required List<String> weakTopics,
    String difficulty = 'medium',
  }) async {
    if (!_useLiveApi) {
      return _mockPractice(subject, weakTopics, difficulty);
    }

    final weak = weakTopics.isEmpty
        ? '(no recorded mistakes yet — give a balanced mixed review set)'
        : weakTopics.map((e) => '- $e').join('\n');

    final system =
        'You are an experienced MESC tutor for grade 10 in Kazakhstan. '
        'Write concise practice in ${subject.name}. Output Markdown only: '
        'numbered exercises, then an answer key section. '
        'Difficulty: $difficulty. Keep it exam-realistic and short.';

    final user =
        'Weak areas / mistakes to emphasize:\n$weak\n'
        'Include 6 exercises Mix MCQ-style (written as short prompts), 2 short constructed response.';

    return _chatCompletionText(
      model: kOpenAiModel,
      temperature: 0.7,
      messages: [
        {'role': 'system', 'content': system},
        {'role': 'user', 'content': user},
      ],
    );
  }

  /// Likely exam topics for MESC 2026: merges static anchors + AI elaboration when online.
  ///
  /// **Example system prompt:** numbered Markdown forecast list.
  /// **Example user prompt:** subject + prior bullet topics from curriculum signals.
  Future<List<String>> predictExam(Subject subject) async {
    final base = List<String>.from(
      kStaticExamTopics2026[subject.id] ?? const ['General review priorities'],
    );

    if (!_useLiveApi) {
      return [
        ...base,
        'AI insight (offline): focus on mixed-format tasks and timing.',
      ];
    }

    final system =
        'You help predict likely topics for MESC 2026 in Kazakhstan for grade 10. '
        'Return a numbered Markdown list (max 8 items). Each item: bold title, '
        'then one short rationale sentence. Use the provided priors but you may refine them.';

    final user =
        'Subject: ${subject.name}\nPriors:\n${base.map((e) => '- $e').join('\n')}';

    final text = await _chatCompletionText(
      model: kOpenAiModel,
      temperature: 0.45,
      messages: [
        {'role': 'system', 'content': system},
        {'role': 'user', 'content': user},
      ],
    );

    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    if (lines.length >= 4) return lines;

    return [...base, ...lines];
  }

  Future<String> _chatCompletionText({
    required String model,
    required double temperature,
    required List<Map<String, String>> messages,
  }) async {
    final body = {
      'model': model,
      'temperature': temperature,
      'messages': messages,
    };

    final res = await _client.post(
      Uri.parse(_openAiUrl),
      headers: {
        'Authorization': 'Bearer $kOpenAiApiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('OpenAI HTTP ${res.statusCode}: ${res.body}');
    }

    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final choice = (decoded['choices'] as List).first as Map<String, dynamic>;
    final msg = choice['message'] as Map<String, dynamic>;
    return (msg['content'] as String?)?.trim() ?? '';
  }

  AnalysisResult _parseAnalysis(String content, {required String fallbackRaw}) {
    try {
      final extracted = _extractJsonObject(content);
      final map = jsonDecode(extracted) as Map<String, dynamic>;
      final scoreRaw = (map['score'] as String?)?.trim().toUpperCase() ?? 'B';
      final scoreLetter = scoreRaw.isNotEmpty ? scoreRaw[0] : 'B';
      final mistakesRaw = map['mistakes'];
      final mistakes = switch (mistakesRaw) {
        final List l => l.map((e) => '$e').toList(),
        final String s when s.isNotEmpty => [s],
        _ => <String>[],
      };
      final improved =
          (map['improved'] as String?)?.trim() ??
          (map['improved_answer'] as String?)?.trim() ??
          '';
      return AnalysisResult(
        scoreLetter: scoreLetter,
        mistakes: mistakes.isEmpty ? ['No specific mistakes listed by model.'] : mistakes,
        improvedAnswer: improved.isEmpty ? 'Try expanding steps and definitions.' : improved,
        rawModelText: content,
      );
    } catch (_) {
      return AnalysisResult(
        scoreLetter: 'B',
        mistakes: ['Could not parse JSON model output; showing raw text instead.'],
        improvedAnswer: content,
        rawModelText: fallbackRaw,
      );
    }
  }

  String _extractJsonObject(String text) {
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start >= 0 && end > start) {
      return text.substring(start, end + 1);
    }
    return text;
  }

  String _analyzeSystemPrompt(String subjectName) {
    return '''
You grade a grade-10 student handwritten/typed exam-style answer for Kazakhstan MESC-style assessments.
Subject context: $subjectName.

Return ONLY valid JSON with keys:
- "score": one letter "A", "B", or "C" (exam bucket).
- "mistakes": array of short bullet strings (max 6).
- "improved": a concise improved model answer in the same language mix as the student.

Rules:
- Be constructive and specific.
- If the answer is strong with minor issues, use "A".
- If partially correct, "B".
- If major gaps, "C".
'''.trim();
  }

  String _truncate(String s, int maxChars) {
    if (s.length <= maxChars) return s;
    return '${s.substring(0, maxChars)}\n...[truncated]';
  }

  AnalysisResult _mockAnalyze(String text, Subject subject) {
    final len = text.length;
    final score = len > 400 ? 'B' : (len > 120 ? 'B' : 'C');
    return AnalysisResult(
      scoreLetter: score,
      mistakes: [
        'Demo mode: connect OPENAI_API_KEY for real grading.',
        if (subject.id == 'informatics')
          'Check edge cases and state clearly what algorithm does.'
        else
          'Clarify definitions before applying formulas or rules.',
        'Add a short concluding sentence that answers the prompt directly.',
      ],
      improvedAnswer:
          'Here is a tighter ${subject.shortLabel} answer template:\n'
          '1) Restate the task.\n'
          '2) Show reasoning step-by-step.\n'
          '3) Finish with an explicit conclusion.',
    );
  }

  String _mockPractice(Subject subject, List<String> weak, String difficulty) {
    final focus = weak.isEmpty ? 'general review' : weak.take(4).join(', ');
    return '''
## Practice — ${subject.name} ($difficulty)

1. **Recall**: Explain one core idea related to: $focus.
2. **Apply**: Solve a short exam-style task under 6 minutes.
3. **Compare**: Write two similarities + two differences between two related concepts.
4. **Error hunt**: Find the intentional mistake in the sample solution below and fix it.

_Sample (with a mistake)_:  
"A quadratic always has two real roots."

**Answer key (demo)**  
- Roots depend on discriminant D = b² − 4ac.  
- Retry with your own example where D < 0.

*(Live AI mode will personalize this list.)*
'''.trim();
  }

  void dispose() {
    _client.close();
  }
}
