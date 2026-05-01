import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/analysis_result.dart';
import '../../models/subject.dart';
import '../../providers/progress_provider.dart';
import '../../services/cached_ai_service.dart';
import '../../services/mistake_storage_service.dart';
import '../../services/ocr_service.dart';
import '../../utils/strings_ru.dart';
import '../app_feedback.dart';

class CheckWorkTab extends StatefulWidget {
  const CheckWorkTab({
    super.key,
    required this.subject,
    required this.ai,
    required this.ocr,
    required this.mistakes,
  });

  final Subject subject;
  final CachedAiService ai;
  final OcrService ocr;
  final MistakeStorageService mistakes;

  @override
  State<CheckWorkTab> createState() => _CheckWorkTabState();
}

class _CheckWorkTabState extends State<CheckWorkTab> {
  final _controller = TextEditingController();
  final _picker = ImagePicker();
  AnalysisResult? _result;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _runOcr(String path) async {
    try {
      final text = await widget.ocr.recognizeFromFile(path);
      if (!mounted) return;
      setState(() => _controller.text = text);
      showAppSnack(context, Ru.ocrDone);
    } catch (e) {
      if (!mounted) return;
      showAppSnack(context, Ru.ocrFail(e), error: true);
    }
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final img = await _picker.pickImage(source: source, imageQuality: 92);
      if (img == null) return;
      await _runOcr(img.path);
    } catch (e) {
      if (!mounted) return;
      showAppSnack(context, Ru.pickFail(e), error: true);
    }
  }

  Future<void> _analyze() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      showAppSnack(context, Ru.needText, error: true);
      return;
    }

    final progress = context.read<ProgressNotifier>();

    try {
      final payload = await showAppLoading(
        context,
        widget.ai.analyzeAnswer(text, widget.subject),
        message: Ru.analyzing,
      );
      if (!mounted || payload == null) return;

      final res = payload.value;
      setState(() => _result = res);

      if (!payload.fromCache) {
        await progress.recordGradedCheck(widget.subject.id, res.scoreLetter);
        for (final m in res.mistakes) {
          await widget.mistakes.appendMistake(widget.subject.id, m);
        }
        if (!mounted) return;
        showAppSnack(context, Ru.feedbackSaved);
      } else {
        if (!mounted) return;
        showAppSnack(context, Ru.feedbackCached);
      }
    } catch (e) {
      if (!mounted) return;
      showAppSnack(context, Ru.analysisFail(e), error: true);
    }
  }

  Color _scoreColor(String letter, ColorScheme cs) {
    return switch (letter.toUpperCase()) {
      'A' => cs.primary,
      'B' => cs.tertiary,
      _ => cs.error,
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      physics: const BouncingScrollPhysics(),
      children: [
        Text(
          Ru.checkIntro,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            CupertinoButton.filled(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              borderRadius: BorderRadius.circular(14),
              onPressed: () => _pick(ImageSource.gallery),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(CupertinoIcons.photo),
                  SizedBox(width: 8),
                  Text(Ru.gallery),
                ],
              ),
            ),
            CupertinoButton.filled(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              borderRadius: BorderRadius.circular(14),
              onPressed: () => _pick(ImageSource.camera),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(CupertinoIcons.camera_fill),
                  SizedBox(width: 8),
                  Text(Ru.camera),
                ],
              ),
            ),
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              color: scheme.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
              onPressed: _analyze,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(CupertinoIcons.wand_stars, color: scheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    Ru.analyze,
                    style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        CupertinoTextField(
          controller: _controller,
          minLines: 8,
          maxLines: 18,
          padding: const EdgeInsets.all(14),
          placeholder: Ru.answerHint,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: scheme.outline.withValues(alpha: 0.35)),
            color: scheme.surface.withValues(alpha: 0.85),
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: _result == null
              ? const SizedBox.shrink(key: ValueKey<String>('empty'))
              : Container(
                  key: ValueKey<String>('${_result!.scoreLetter}:${_result!.improvedAnswer.hashCode}'),
                  margin: const EdgeInsets.only(top: 18),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: scheme.surface.withValues(alpha: 0.92),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(Ru.scoreTitle, style: Theme.of(context).textTheme.titleMedium),
                          const Spacer(),
                          if (_result!.fromCache)
                            Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(999),
                                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.65),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(CupertinoIcons.clock, size: 14, color: scheme.primary),
                                    const SizedBox(width: 6),
                                    Text(
                                      Ru.cachedBadge,
                                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                            color: scheme.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          CircleAvatar(
                            backgroundColor: _scoreColor(_result!.scoreLetter, scheme).withValues(alpha: 0.18),
                            foregroundColor: _scoreColor(_result!.scoreLetter, scheme),
                            child: Text(
                              _result!.scoreLetter,
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(Ru.mistakesTitle, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      ..._result!.mistakes.map(
                        (m) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('• ', style: Theme.of(context).textTheme.bodyLarge),
                              Expanded(child: Text(m)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(Ru.improvedTitle, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      SelectableText(_result!.improvedAnswer),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
