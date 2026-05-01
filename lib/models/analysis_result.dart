/// Structured AI feedback after analyzing a student answer (typed or OCR).
class AnalysisResult {
  const AnalysisResult({
    required this.scoreLetter,
    required this.mistakes,
    required this.improvedAnswer,
    this.rawModelText,
    this.fromCache = false,
  });

  /// MESC-style bucket: A (strong), B (partial), C (needs work).
  final String scoreLetter;
  final List<String> mistakes;
  final String improvedAnswer;

  /// Optional unparsed model output for debugging.
  final String? rawModelText;

  /// True when served from local AI response cache (skip duplicate mistake logging).
  final bool fromCache;

  AnalysisResult copyWith({
    String? scoreLetter,
    List<String>? mistakes,
    String? improvedAnswer,
    String? rawModelText,
    bool? fromCache,
  }) {
    return AnalysisResult(
      scoreLetter: scoreLetter ?? this.scoreLetter,
      mistakes: mistakes ?? this.mistakes,
      improvedAnswer: improvedAnswer ?? this.improvedAnswer,
      rawModelText: rawModelText ?? this.rawModelText,
      fromCache: fromCache ?? this.fromCache,
    );
  }

  Map<String, dynamic> toJson() => {
        'scoreLetter': scoreLetter,
        'mistakes': mistakes,
        'improvedAnswer': improvedAnswer,
        'rawModelText': rawModelText,
        'fromCache': fromCache,
      };

  factory AnalysisResult.fromJson(Map<String, dynamic> json) {
    final raw = '${json['scoreLetter'] ?? 'B'}'.trim().toUpperCase();
    final letter = raw.isEmpty ? 'B' : raw[0];
    return AnalysisResult(
      scoreLetter: letter,
      mistakes:
          (json['mistakes'] as List?)?.map((e) => '$e').toList() ?? const [],
      improvedAnswer: '${json['improvedAnswer'] ?? ''}',
      rawModelText: json['rawModelText'] as String?,
      fromCache: json['fromCache'] == true,
    );
  }}
