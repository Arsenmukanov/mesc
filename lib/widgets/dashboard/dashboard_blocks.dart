import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../utils/strings_ru.dart';

/// Icon + title row for dashboard sections.
class DashboardSectionHeader extends StatelessWidget {
  const DashboardSectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = iconColor ?? scheme.primary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: c),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.15,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Live countdown to [examEnd] — без анимированных «бегущих» эффектов.
class ExamCountdownCard extends StatefulWidget {
  const ExamCountdownCard({
    super.key,
    required this.examEnd,
    required this.accent,
  });

  final DateTime examEnd;
  final Color accent;

  @override
  State<ExamCountdownCard> createState() => _ExamCountdownCardState();
}

class _ExamCountdownCardState extends State<ExamCountdownCard> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _label() {
    final now = DateTime.now();
    final examDay = DateTime(widget.examEnd.year, widget.examEnd.month, widget.examEnd.day);
    final today = DateTime(now.year, now.month, now.day);
    final d = examDay.difference(today).inDays;
    return Ru.examDaysLeft(d);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sub = Ru.mescDateLine(widget.examEnd.month, widget.examEnd.day);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: scheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                  alpha: scheme.brightness == Brightness.dark ? 0.22 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: widget.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(CupertinoIcons.calendar, color: widget.accent, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Ru.examCardTitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _label(),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                    ),
                    Text(
                      sub,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Completed tasks, weak topics count, circular momentum.
class ProgressOverviewStrip extends StatelessWidget {
  const ProgressOverviewStrip({
    super.key,
    required this.completedTasks,
    required this.weakTopicsCount,
    required this.progress01,
    required this.accent,
    this.weakLoading = false,
  });

  final int completedTasks;
  final int weakTopicsCount;
  final double progress01;
  final Color accent;
  final bool weakLoading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final safe = progress01.clamp(0.0, 1.0);

    Widget miniStat(IconData i, String label, String value, Color col) {
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(i, size: 18, color: col),
            const SizedBox(height: 6),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.secondary),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                  alpha: scheme.brightness == Brightness.dark ? 0.22 : 0.035),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 78,
              height: 78,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: 1,
                      strokeWidth: 6,
                      color: scheme.surfaceContainerHighest.withValues(alpha: 0.85),
                    ),
                  ),
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: safe == 0 ? null : safe,
                      strokeWidth: 6,
                      color: accent,
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Text(
                    '${(safe * 100).round()}%',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Ru.progressInnerTitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.secondary,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      miniStat(CupertinoIcons.check_mark_circled_solid, Ru.completedLabel, '$completedTasks', accent),
                      miniStat(
                        CupertinoIcons.flame_fill,
                        Ru.weakCountLabel,
                        weakLoading ? Ru.weakLoading : '$weakTopicsCount',
                        scheme.secondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: safe == 0 ? null : safe,
                      minHeight: 6,
                      backgroundColor: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                      valueColor: AlwaysStoppedAnimation<Color>(accent.withValues(alpha: 0.85)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Персональные подсказки и три действия разными цветами.
class AiRecommendationsBlock extends StatelessWidget {
  const AiRecommendationsBlock({
    super.key,
    required this.focusSubjectName,
    required this.weakTopicsCount,
    required this.cardTint,
    required this.checkBtnColor,
    required this.practiceBtnColor,
    required this.theoryBtnColor,
    required this.onOpenPractice,
    required this.onOpenCheck,
    required this.onOpenTheory,
  });

  final String focusSubjectName;
  final int weakTopicsCount;
  final Color cardTint;
  final Color checkBtnColor;
  final Color practiceBtnColor;
  final Color theoryBtnColor;
  final VoidCallback onOpenPractice;
  final VoidCallback onOpenCheck;
  final VoidCallback onOpenTheory;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tips = <String>[
      if (weakTopicsCount > 0) Ru.aiTipWeak(weakTopicsCount) else Ru.aiTipNoWeak,
      Ru.aiTipPriority(focusSubjectName),
      Ru.aiTipLoop,
    ];

    ButtonStyle chip(Color bg) => FilledButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          minimumSize: const Size(0, 34),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          foregroundColor: Colors.white,
          backgroundColor: bg,
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Color.alphaBlend(cardTint.withValues(alpha: 0.09), scheme.surface),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                  alpha: scheme.brightness == Brightness.dark ? 0.18 : 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(CupertinoIcons.sparkles, color: cardTint, size: 22),
                const SizedBox(width: 8),
                Text(
                  Ru.aiBlockTitle,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              Ru.aiBlockSubtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.secondary),
            ),
            const SizedBox(height: 12),
            for (final line in tips)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Icon(CupertinoIcons.smallcircle_fill_circle,
                          size: 10, color: cardTint.withValues(alpha: 0.75)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(line, style: Theme.of(context).textTheme.bodyMedium),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  style: chip(checkBtnColor),
                  onPressed: onOpenCheck,
                  child: const Text(Ru.btnCheck),
                ),
                FilledButton(
                  style: chip(practiceBtnColor),
                  onPressed: onOpenPractice,
                  child: const Text(Ru.btnPractice),
                ),
                FilledButton(
                  style: chip(theoryBtnColor),
                  onPressed: onOpenTheory,
                  child: const Text(Ru.btnTheory),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Continue tile + compact resume control.
class ContinueLearningBlock extends StatelessWidget {
  const ContinueLearningBlock({
    super.key,
    required this.subjectName,
    required this.accent,
    required this.onResume,
  });

  final String subjectName;
  final Color accent;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                  alpha: scheme.brightness == Brightness.dark ? 0.22 : 0.035),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(CupertinoIcons.play_circle_fill, color: accent, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Ru.continueTitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.secondary,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    Ru.continueSubtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subjectName,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                elevation: 0,
                backgroundColor: accent.withValues(alpha: 0.88),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                minimumSize: const Size(0, 34),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: onResume,
              child: const Text(Ru.resume),
            ),
          ],
        ),
      ),
    );
  }
}
