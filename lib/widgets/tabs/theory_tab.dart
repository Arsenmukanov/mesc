import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';

import '../../models/subject.dart';
import '../../providers/progress_provider.dart';
import '../../services/theory_repository.dart';
import '../../utils/strings_ru.dart';

class TheoryTab extends StatefulWidget {
  const TheoryTab({
    super.key,
    required this.subject,
    required this.theory,
  });

  final Subject subject;
  final TheoryRepository theory;

  @override
  State<TheoryTab> createState() => _TheoryTabState();
}

class _TheoryTabState extends State<TheoryTab> {
  bool _loggedOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || _loggedOpen) return;
      _loggedOpen = true;
      await context.read<ProgressNotifier>().recordTheoryOpen(widget.subject.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FutureBuilder<String>(
      future: widget.theory.markdownFor(widget.subject.id),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CupertinoActivityIndicator(radius: 14));
        }
        if (snap.hasError) {
          return Center(child: Text(Ru.theoryLoadFail(snap.error ?? '')));
        }

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          child: Markdown(
            key: ValueKey<String>('${widget.subject.id}-${snap.data.hashCode}'),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            data: snap.data ?? '',
            selectable: true,
            styleSheet: MarkdownStyleSheet(
              p: Theme.of(context).textTheme.bodyLarge,
              h1: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              h2: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              horizontalRuleDecoration: BoxDecoration(
                border: Border(top: BorderSide(color: scheme.outline.withValues(alpha: 0.22))),
              ),
            ),
          ),
        );
      },
    );
  }
}
