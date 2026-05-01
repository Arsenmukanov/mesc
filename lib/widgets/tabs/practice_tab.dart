import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';

import '../../models/subject.dart';
import '../../providers/progress_provider.dart';
import '../../services/cached_ai_service.dart';
import '../../services/mistake_storage_service.dart';
import '../../utils/strings_ru.dart';
import '../app_feedback.dart';

class PracticeTab extends StatefulWidget {
  const PracticeTab({
    super.key,
    required this.subject,
    required this.ai,
    required this.mistakes,
  });

  final Subject subject;
  final CachedAiService ai;
  final MistakeStorageService mistakes;

  @override
  State<PracticeTab> createState() => _PracticeTabState();
}

class _PracticeTabState extends State<PracticeTab> {
  String _difficulty = 'medium';
  List<String> _stored = [];
  String? _markdown;
  bool _forceRefreshNext = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  int _segmentForDifficulty(String d) => switch (d) {
        'easy' => 0,
        'medium' => 1,
        _ => 2,
      };

  String _difficultyFromSegment(int? v) => switch (v) {
        0 => 'easy',
        1 => 'medium',
        _ => 'hard',
      };

  Future<void> _reload() async {
    final list = await widget.mistakes.loadMistakes(widget.subject.id);
    if (!mounted) return;
    setState(() => _stored = list);
  }

  Future<void> _generate() async {
    final progress = context.read<ProgressNotifier>();
    try {
      final force = _forceRefreshNext;
      final payload = await showAppLoading(
        context,
        widget.ai.generatePractice(
          subject: widget.subject,
          weakTopics: _stored,
          difficulty: _difficulty,
          forceRefresh: force,
        ),
        message: Ru.generatingPractice(force),
      );
      if (!mounted) return;
      _forceRefreshNext = false;

      if (payload == null) return;
      setState(() => _markdown = payload.value);
      await progress.recordPracticeRun(widget.subject.id);

      if (!mounted) return;
      showAppSnack(
        context,
        payload.fromCache ? Ru.practiceLoadedCache : Ru.practiceGenerated,
      );
    } catch (e) {
      if (!mounted) return;
      showAppSnack(context, Ru.practiceFail(e), error: true);
    }
  }

  Future<void> _clearMistakes() async {
    await widget.mistakes.clear(widget.subject.id);
    await _reload();
    if (!mounted) return;
    showAppSnack(context, Ru.mistakesCleared);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      physics: const BouncingScrollPhysics(),
      children: [
        Text(
          Ru.practiceIntro,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 14),
        CupertinoSlidingSegmentedControl<int>(
          groupValue: _segmentForDifficulty(_difficulty),
          children: {
            0: const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text(Ru.practiceEasy),
            ),
            1: const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text(Ru.practiceMedium),
            ),
            2: const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text(Ru.practiceHard),
            ),
          },
          onValueChanged: (v) => setState(() => _difficulty = _difficultyFromSegment(v)),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _reload,
              child: Icon(CupertinoIcons.arrow_clockwise, color: scheme.primary),
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () {
                setState(() => _forceRefreshNext = true);
                showAppSnack(context, Ru.nextFreshCache);
              },
              child: Icon(CupertinoIcons.bolt_fill, color: scheme.primary),
            ),
            const Spacer(),
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              color: scheme.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
              onPressed: _stored.isEmpty ? null : _clearMistakes,
              child: Text(
                Ru.clearMistakes,
                style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        CupertinoButton.filled(
          padding: const EdgeInsets.symmetric(vertical: 14),
          borderRadius: BorderRadius.circular(14),
          onPressed: _generate,
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(CupertinoIcons.square_stack_fill),
              SizedBox(width: 10),
              Text(Ru.generatePractice),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(Ru.storedMistakes(_stored.length), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        if (_stored.isEmpty)
          Text(
            Ru.practiceEmpty,
            style: Theme.of(context).textTheme.bodyMedium,
          )
        else
          ..._stored.reversed.take(8).map(
                (m) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(CupertinoIcons.bolt_fill, size: 18, color: scheme.primary.withValues(alpha: 0.85)),
                      const SizedBox(width: 8),
                      Expanded(child: Text(m)),
                    ],
                  ),
                ),
              ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOutCubic,
          child: _markdown == null
              ? const SizedBox.shrink(key: ValueKey<String>('practice-empty'))
              : Column(
                  key: ValueKey<String>(_markdown!.hashCode.toString()),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 18),
                    MarkdownBody(data: _markdown!),
                  ],
                ),
        ),
      ],
    );
  }
}
