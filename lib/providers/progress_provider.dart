import 'package:flutter/foundation.dart';

import '../models/subject_progress.dart';
import '../services/progress_service.dart';
import '../utils/constants.dart';

class ProgressNotifier extends ChangeNotifier {
  ProgressNotifier(this._service);

  final ProgressService _service;

  Map<String, SubjectProgress> _map = {};

  Map<String, SubjectProgress> get snapshot => Map.unmodifiable(_map);

  SubjectProgress progressFor(String subjectId) =>
      _map[subjectId] ?? SubjectProgress.zero;

  /// Mean activity intensity across all eight subjects \[0,1\].
  double get overallActivity {
    if (kSubjects.isEmpty) return 0;
    var sum = 0.0;
    for (final s in kSubjects) {
      sum += progressFor(s.id).activityScore;
    }
    return sum / kSubjects.length;
  }

  int get totalChecks =>
      kSubjects.map((s) => progressFor(s.id).checksCompleted).fold<int>(0, (a, b) => a + b);

  /// Checks + practice + theory opens across all subjects (dashboard “completed”).
  int get totalCompletedActivities => kSubjects.fold<int>(
        0,
        (sum, s) {
          final p = progressFor(s.id);
          return sum + p.checksCompleted + p.practiceRuns + p.theoryOpens;
        },
      );

  Future<void> load() async {
    _map = await _service.loadAll();
    notifyListeners();
  }

  Future<void> _persist(String id, SubjectProgress next) async {
    _map = {..._map, id: next};
    await _service.saveAll(_map);
    notifyListeners();
  }

  Future<void> recordGradedCheck(String subjectId, String scoreLetter) async {
    final cur = progressFor(subjectId);
    final now = DateTime.now().millisecondsSinceEpoch;
    final letter = scoreLetter.toUpperCase();
    await _persist(
      subjectId,
      cur.copyWith(
        checksCompleted: cur.checksCompleted + 1,
        scoreA: letter == 'A' ? cur.scoreA + 1 : cur.scoreA,
        scoreB: letter == 'B' ? cur.scoreB + 1 : cur.scoreB,
        scoreC: letter == 'C' ? cur.scoreC + 1 : cur.scoreC,
        lastUpdatedMs: now,
      ),
    );
  }

  Future<void> recordPracticeRun(String subjectId) async {
    final cur = progressFor(subjectId);
    final now = DateTime.now().millisecondsSinceEpoch;
    await _persist(
      subjectId,
      cur.copyWith(
        practiceRuns: cur.practiceRuns + 1,
        lastUpdatedMs: now,
      ),
    );
  }

  Future<void> recordPredictionRefresh(String subjectId) async {
    final cur = progressFor(subjectId);
    final now = DateTime.now().millisecondsSinceEpoch;
    await _persist(
      subjectId,
      cur.copyWith(
        predictionRefreshes: cur.predictionRefreshes + 1,
        lastUpdatedMs: now,
      ),
    );
  }

  Future<void> recordTheoryOpen(String subjectId) async {
    final cur = progressFor(subjectId);
    final now = DateTime.now().millisecondsSinceEpoch;
    await _persist(
      subjectId,
      cur.copyWith(
        theoryOpens: cur.theoryOpens + 1,
        lastUpdatedMs: now,
      ),
    );
  }
}
