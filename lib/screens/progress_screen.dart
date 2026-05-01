import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_providers.dart';
import '../utils/block_palette.dart';
import '../utils/constants.dart';
import '../utils/strings_ru.dart';
import '../widgets/ui/surface_card.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = context.watch<ProgressNotifier>();
    final overall = progress.overallActivity.clamp(0.0, 1.0);
    final fid = context.watch<MainSubjectNotifier>().focusId!;
    final ordered = subjectsVisibleForProfile(fid);

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
          sliver: SliverToBoxAdapter(
            child: Text(Ru.progressScreenTitle, style: Theme.of(context).textTheme.headlineSmall),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
          sliver: SliverToBoxAdapter(
            child: SurfaceCard(
              radius: 12,
              showBorder: false,
              padding: const EdgeInsets.all(16),
              backgroundColor: Color.alphaBlend(BlockPalette.at(0).withValues(alpha: 0.08), scheme.surface),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.insights_rounded, color: BlockPalette.at(0), size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          Ru.momentumTitle,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        '${(overall * 100).round()}%',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: BlockPalette.at(0),
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: overall,
                      minHeight: 8,
                      backgroundColor: scheme.surfaceContainerHighest.withValues(alpha: 0.65),
                      valueColor: AlwaysStoppedAnimation<Color>(BlockPalette.at(0).withValues(alpha: 0.9)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    Ru.checksSummary(progress.totalChecks, kSubjects.length),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList.separated(
            itemCount: ordered.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final s = ordered[i];
              final p = progress.progressFor(s.id);
              final v = p.activityScore.clamp(0.0, 1.0);
              final tint = BlockPalette.at(i + 1);
              return SurfaceCard(
                radius: 12,
                showBorder: false,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                backgroundColor: Color.alphaBlend(tint.withValues(alpha: 0.07), scheme.surface),
                child: Row(
                  children: [
                    Icon(s.icon, color: tint, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.name, style: Theme.of(context).textTheme.titleSmall),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: v == 0 ? null : v,
                              minHeight: 5,
                              backgroundColor: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                              valueColor: AlwaysStoppedAnimation<Color>(tint.withValues(alpha: 0.8)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${(v * 100).round()}%',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: tint,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 28)),
      ],
    );
  }
}
