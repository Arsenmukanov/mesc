import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';

import '../providers/app_providers.dart';
import '../services/cached_ai_service.dart';
import '../utils/block_palette.dart';
import '../utils/strings_ru.dart';
import '../widgets/ui/scale_tap.dart';
import 'subject_screen.dart';

class AiAssistantScreen extends StatelessWidget {
  const AiAssistantScreen({super.key});

  static const List<String> _prompts = [Ru.aiPrompt1, Ru.aiPrompt2, Ru.aiPrompt3];

  @override
  Widget build(BuildContext context) {
    final stem = context.watch<MainSubjectNotifier>().stemSubject;
    final head = BlockPalette.at(2);
    final scheme = Theme.of(context).colorScheme;

    Future<void> runPrompt(String prompt) async {
      final ai = context.read<CachedAiService>();
      final messenger = ScaffoldMessenger.of(context);
      messenger.showSnackBar(
        SnackBar(
          content: const Text(Ru.generating),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
      try {
        final payload = await ai.generatePractice(
          subject: stem,
          weakTopics: [prompt],
          difficulty: 'medium',
        );
        if (!context.mounted) return;
        messenger.hideCurrentSnackBar();
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          backgroundColor: scheme.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          builder: (ctx) => DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.55,
            minChildSize: 0.35,
            maxChildSize: 0.92,
            builder: (_, scroll) => SingleChildScrollView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(CupertinoIcons.sparkles, color: head),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${Ru.navAi} · ${stem.shortLabel}',
                          style: Theme.of(ctx).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      if (payload.fromCache)
                        Text(
                          Ru.cached,
                          style: Theme.of(ctx).textTheme.labelSmall?.copyWith(color: scheme.secondary),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  MarkdownBody(data: payload.value),
                ],
              ),
            ),
          ),
        );
      } catch (e) {
        if (!context.mounted) return;
        messenger.hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), behavior: SnackBarBehavior.floating),
        );
      }
    }

    ButtonStyle action(Color bg) => FilledButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          minimumSize: const Size(0, 38),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          backgroundColor: bg,
          foregroundColor: Colors.white,
        );

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: head.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(CupertinoIcons.sparkles, color: head, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Ru.aiAssistantTitle,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 22),
                      ),
                      Text(
                        Ru.aiAssistantFocus(stem.name),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.secondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Text(
              Ru.aiQuickPrompts,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList.separated(
            itemCount: _prompts.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final p = _prompts[i];
              final dot = BlockPalette.at(i);
              return ScaleTap(
                onTap: () => runPrompt(p),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: Color.alphaBlend(dot.withValues(alpha: 0.07), scheme.surface),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                            alpha: scheme.brightness == Brightness.dark ? 0.18 : 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(CupertinoIcons.chat_bubble_text_fill, color: dot, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          p,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                        ),
                      ),
                      Icon(CupertinoIcons.chevron_forward, size: 16, color: scheme.secondary),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          sliver: SliverToBoxAdapter(
            child: Text(
              Ru.aiJumpTools,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  style: action(BlockPalette.at(3)),
                  onPressed: () => Navigator.of(context).push(
                    SubjectScreen.route(stem, initialTabIndex: 0),
                  ),
                  child: const Text(Ru.aiCheckWork),
                ),
                FilledButton(
                  style: action(BlockPalette.at(4)),
                  onPressed: () => Navigator.of(context).push(
                    SubjectScreen.route(stem, initialTabIndex: 1),
                  ),
                  child: const Text(Ru.btnPractice),
                ),
                FilledButton(
                  style: action(BlockPalette.at(0)),
                  onPressed: () => Navigator.of(context).push(
                    SubjectScreen.route(stem, initialTabIndex: 2),
                  ),
                  child: const Text(Ru.btnTheory),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 28)),
      ],
    );
  }
}
