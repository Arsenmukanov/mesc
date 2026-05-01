import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subject.dart';
import '../providers/progress_provider.dart';
import '../utils/block_palette.dart';
import '../utils/strings_ru.dart';
import '../widgets/ui/surface_card.dart';

class SubjectProgressStrip extends StatelessWidget {
  const SubjectProgressStrip({super.key, required this.subject});

  final Subject subject;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = BlockPalette.forSubjectId(subject.id);
    final p = context.watch<ProgressNotifier>().progressFor(subject.id);
    final graded = p.gradedSessions == 0 ? 1 : p.gradedSessions;
    final aShare = p.scoreA / graded;

    return SurfaceCard(
      radius: 12,
      showBorder: false,
      padding: const EdgeInsets.all(14),
      backgroundColor: Color.alphaBlend(accent.withValues(alpha: 0.06), scheme.surface),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_graph_rounded, size: 18, color: accent),
              const SizedBox(width: 8),
              Text(Ru.subjectProgressTitle, style: Theme.of(context).textTheme.titleSmall),
              const Spacer(),
              Text(
                '${(p.activityScore * 100).round()}%',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: p.activityScore.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
              valueColor: AlwaysStoppedAnimation<Color>(accent.withValues(alpha: 0.85)),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Metric(label: Ru.metricChecks, value: '${p.checksCompleted}', scheme: scheme),
              _Metric(label: Ru.metricPractice, value: '${p.practiceRuns}', scheme: scheme),
              _Metric(label: Ru.metricTheory, value: '${p.theoryOpens}', scheme: scheme),
              _Metric(label: Ru.metricARate, value: '${(aShare * 100).round()}%', scheme: scheme),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.scheme,
  });

  final String label;
  final String value;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
      ),
      child: Text(
        '$label · $value',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: scheme.onSurface.withValues(alpha: 0.88),
            ),
      ),
    );
  }
}
