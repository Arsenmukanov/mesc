import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subject.dart';
import '../providers/app_providers.dart';
import '../services/mistake_storage_service.dart';
import '../utils/block_palette.dart';
import '../utils/constants.dart';
import '../utils/strings_ru.dart';
import '../widgets/dashboard/dashboard_blocks.dart';
import '../widgets/ui/scale_tap.dart';
import '../widgets/ui/surface_card.dart';
import 'subject_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<(Subject, String)> _weakTopics = [];
  bool _weakLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _reloadWeak();
    });
  }

  Future<void> _reloadWeak() async {
    setState(() => _weakLoading = true);
    final mistakes = context.read<MistakeStorageService>();
    final main = context.read<MainSubjectNotifier>();
    final fid = main.focusId;
    final raw = await mistakes.recentMistakePerSubject();
    if (fid != null) {
      final visible = subjectsVisibleForProfile(fid).map((s) => s.id).toSet();
      raw.retainWhere((e) => visible.contains(e.$1.id));
      raw.sort((a, b) {
        int rank(String id) => id == fid ? 0 : 1;
        return rank(a.$1.id).compareTo(rank(b.$1.id));
      });
    }
    if (!mounted) return;
    setState(() {
      _weakTopics = raw;
      _weakLoading = false;
    });
  }

  Future<void> _onRefresh() async {
    await _reloadWeak();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final progress = context.watch<ProgressNotifier>();
    final main = context.watch<MainSubjectNotifier>();
    final hints = context.watch<SessionHintsNotifier>();
    final streak = context.watch<StreakNotifier>();
    final stem = main.stemSubject;
    final continueSubject =
        subjectById(hints.lastOpenedSubjectId ?? '') ?? stem;
    final overall = progress.overallActivity.clamp(0.0, 1.0);

    final c0 = BlockPalette.at(0);
    final c1 = BlockPalette.at(1);
    final c2 = BlockPalette.at(2);
    final c3 = BlockPalette.at(3);
    final c4 = BlockPalette.at(4);

    void openStem(int tab) {
      Navigator.of(context).push(SubjectScreen.route(stem, initialTabIndex: tab));
    }

    return RefreshIndicator(
      color: c2,
      onRefresh: _onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      Ru.greeting(auth.email),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: c4.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      Ru.streakDays(streak.days),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: BlockPalette.at(4),
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: DashboardSectionHeader(
              icon: CupertinoIcons.calendar,
              title: Ru.sectionExam,
              iconColor: c0,
            ),
          ),
          SliverToBoxAdapter(
            child: ExamCountdownCard(examEnd: kMescExamDate, accent: c0),
          ),
          SliverToBoxAdapter(
            child: DashboardSectionHeader(
              icon: CupertinoIcons.chart_pie_fill,
              title: Ru.sectionProgress,
              iconColor: c1,
            ),
          ),
          SliverToBoxAdapter(
            child: ProgressOverviewStrip(
              completedTasks: progress.totalCompletedActivities,
              weakTopicsCount: _weakTopics.length,
              progress01: overall,
              accent: c1,
              weakLoading: _weakLoading,
            ),
          ),
          SliverToBoxAdapter(
            child: DashboardSectionHeader(
              icon: CupertinoIcons.sparkles,
              title: Ru.sectionAi,
              iconColor: c2,
            ),
          ),
          SliverToBoxAdapter(
            child: AiRecommendationsBlock(
              focusSubjectName: stem.name,
              weakTopicsCount: _weakTopics.length,
              cardTint: c2,
              checkBtnColor: BlockPalette.at(3),
              practiceBtnColor: BlockPalette.at(4),
              theoryBtnColor: BlockPalette.at(0),
              onOpenPractice: () => openStem(1),
              onOpenCheck: () => openStem(0),
              onOpenTheory: () => openStem(2),
            ),
          ),
          SliverToBoxAdapter(
            child: DashboardSectionHeader(
              icon: CupertinoIcons.play_circle_fill,
              title: Ru.sectionContinue,
              iconColor: c3,
            ),
          ),
          SliverToBoxAdapter(
            child: ContinueLearningBlock(
              subjectName: continueSubject.name,
              accent: c3,
              onResume: () => Navigator.of(context).push(SubjectScreen.route(continueSubject)),
            ),
          ),
          SliverToBoxAdapter(
            child: DashboardSectionHeader(
              icon: CupertinoIcons.flame_fill,
              title: Ru.sectionWeak,
              iconColor: c4,
            ),
          ),
          SliverToBoxAdapter(child: _WeakTopicsRow(topics: _weakTopics, loading: _weakLoading)),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
        ],
      ),
    );
  }
}

class _WeakTopicsRow extends StatelessWidget {
  const _WeakTopicsRow({required this.topics, required this.loading});

  final List<(Subject, String)> topics;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24, horizontal: 20),
        child: Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))),
      );
    }

    if (topics.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SurfaceCard(
          radius: 12,
          padding: const EdgeInsets.all(14),
          showBorder: false,
          backgroundColor: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
          child: Row(
            children: [
              Icon(CupertinoIcons.check_mark_circled_solid, color: scheme.secondary, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  Ru.weakEmpty,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: topics.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final row = topics[i];
          final tint = BlockPalette.at(i);
          return SizedBox(
            width: 220,
            child: ScaleTap(
              onTap: () => Navigator.of(context).push(
                SubjectScreen.route(row.$1, initialTabIndex: 1),
              ),
              child: SurfaceCard(
                radius: 12,
                padding: const EdgeInsets.all(12),
                showBorder: false,
                backgroundColor: Color.alphaBlend(tint.withValues(alpha: 0.1), scheme.surface),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(CupertinoIcons.flame_fill, color: tint, size: 18),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            row.$1.shortLabel,
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: tint,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Text(
                        row.$2,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
