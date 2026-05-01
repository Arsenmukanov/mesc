import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_providers.dart';
import '../utils/block_palette.dart';
import '../utils/constants.dart';
import '../utils/strings_ru.dart';
import '../widgets/subject_horizontal_tile.dart';
import 'subject_screen.dart';

/// Только профильный предмет + казахский, русский, история.
class SubjectsScreen extends StatelessWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressNotifier>();
    final fid = context.watch<MainSubjectNotifier>().focusId!;
    final visible = subjectsVisibleForProfile(fid);

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Icon(CupertinoIcons.square_grid_2x2_fill,
                    size: 26, color: BlockPalette.at(1)),
                const SizedBox(width: 10),
                Text(Ru.subjectsTitle,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 22)),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
          sliver: SliverToBoxAdapter(
            child: Text(
              Ru.subjectsHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.secondary,
                  ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.05,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final s = visible[i];
                final p01 = progress.progressFor(s.id).activityScore;
                return SubjectHorizontalTile(
                  subject: s,
                  progress01: p01,
                  fixedWidth: null,
                  tint: BlockPalette.at(i),
                  onTap: () => Navigator.of(context).push(SubjectScreen.route(s)),
                );
              },
              childCount: visible.length,
            ),
          ),
        ),
      ],
    );
  }
}
