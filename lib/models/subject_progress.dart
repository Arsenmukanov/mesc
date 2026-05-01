/// Aggregated study signals for one subject (local persistence).
class SubjectProgress {
  const SubjectProgress({
    required this.checksCompleted,
    required this.practiceRuns,
    required this.predictionRefreshes,
    required this.theoryOpens,
    required this.scoreA,
    required this.scoreB,
    required this.scoreC,
    required this.lastUpdatedMs,
  });

  final int checksCompleted;
  final int practiceRuns;
  final int predictionRefreshes;
  final int theoryOpens;
  final int scoreA;
  final int scoreB;
  final int scoreC;
  final int lastUpdatedMs;

  static const SubjectProgress zero = SubjectProgress(
    checksCompleted: 0,
    practiceRuns: 0,
    predictionRefreshes: 0,
    theoryOpens: 0,
    scoreA: 0,
    scoreB: 0,
    scoreC: 0,
    lastUpdatedMs: 0,
  );

  /// Weighted study intensity in \[0,1\] for UI rings (not a formal grade).
  double get activityScore {
    const wCheck = 4.0;
    const wPractice = 3.0;
    const wPredict = 2.0;
    const wTheory = 1.0;
    final raw = checksCompleted * wCheck +
        practiceRuns * wPractice +
        predictionRefreshes * wPredict +
        theoryOpens * wTheory;
    const cap = 48;
    return (raw / cap).clamp(0.0, 1.0);
  }

  int get gradedSessions => scoreA + scoreB + scoreC;

  SubjectProgress copyWith({
    int? checksCompleted,
    int? practiceRuns,
    int? predictionRefreshes,
    int? theoryOpens,
    int? scoreA,
    int? scoreB,
    int? scoreC,
    int? lastUpdatedMs,
  }) {
    return SubjectProgress(
      checksCompleted: checksCompleted ?? this.checksCompleted,
      practiceRuns: practiceRuns ?? this.practiceRuns,
      predictionRefreshes: predictionRefreshes ?? this.predictionRefreshes,
      theoryOpens: theoryOpens ?? this.theoryOpens,
      scoreA: scoreA ?? this.scoreA,
      scoreB: scoreB ?? this.scoreB,
      scoreC: scoreC ?? this.scoreC,
      lastUpdatedMs: lastUpdatedMs ?? this.lastUpdatedMs,
    );
  }

  Map<String, dynamic> toJson() => {
        'checksCompleted': checksCompleted,
        'practiceRuns': practiceRuns,
        'predictionRefreshes': predictionRefreshes,
        'theoryOpens': theoryOpens,
        'scoreA': scoreA,
        'scoreB': scoreB,
        'scoreC': scoreC,
        'lastUpdatedMs': lastUpdatedMs,
      };

  factory SubjectProgress.fromJson(Map<String, dynamic> json) {
    int i(String k) => (json[k] as num?)?.toInt() ?? 0;
    return SubjectProgress(
      checksCompleted: i('checksCompleted'),
      practiceRuns: i('practiceRuns'),
      predictionRefreshes: i('predictionRefreshes'),
      theoryOpens: i('theoryOpens'),
      scoreA: i('scoreA'),
      scoreB: i('scoreB'),
      scoreC: i('scoreC'),
      lastUpdatedMs: i('lastUpdatedMs'),
    );
  }
}
