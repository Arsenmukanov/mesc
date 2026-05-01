import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subject.dart';
import '../providers/app_providers.dart';
import '../services/cached_ai_service.dart';
import '../services/mistake_storage_service.dart';
import '../services/ocr_service.dart';
import '../services/theory_repository.dart';
import '../utils/block_palette.dart';
import '../utils/strings_ru.dart';
import '../widgets/subject_progress_strip.dart';
import '../widgets/tabs/check_work_tab.dart';
import '../widgets/tabs/practice_tab.dart';
import '../widgets/tabs/theory_tab.dart';

class SubjectScreen extends StatefulWidget {
  const SubjectScreen({
    super.key,
    required this.subject,
    this.initialTabIndex = 0,
  });

  final Subject subject;
  final int initialTabIndex;

  static Route<void> route(
    Subject subject, {
    int initialTabIndex = 0,
  }) {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (context, animation, secondaryAnimation) => SubjectScreen(
        subject: subject,
        initialTabIndex: initialTabIndex,
      ),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.035),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<SubjectScreen> createState() => _SubjectScreenState();
}

class _SubjectScreenState extends State<SubjectScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  Subject get subject => widget.subject;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 2),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SessionHintsNotifier>().setLastOpenedSubject(subject.id);
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ai = context.read<CachedAiService>();
    final ocr = context.read<OcrService>();
    final mistakes = context.read<MistakeStorageService>();
    final theory = context.read<TheoryRepository>();
    final accent = BlockPalette.forSubjectId(subject.id);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Hero(
              tag: 'subject_icon_${subject.id}',
              child: Icon(subject.icon, color: accent, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                subject.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: accent,
          indicatorWeight: 2.5,
          labelColor: Theme.of(context).colorScheme.onSurface,
          unselectedLabelColor: Theme.of(context).colorScheme.secondary,
          tabs: const [
            Tab(text: Ru.tabCheck),
            Tab(text: Ru.tabPractice),
            Tab(text: Ru.tabTheory),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: SubjectProgressStrip(subject: subject),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              physics: const BouncingScrollPhysics(),
              children: [
                CheckWorkTab(subject: subject, ai: ai, ocr: ocr, mistakes: mistakes),
                PracticeTab(subject: subject, ai: ai, mistakes: mistakes),
                TheoryTab(subject: subject, theory: theory),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
