import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subject.dart';
import '../providers/app_providers.dart';
import '../utils/block_palette.dart';
import '../utils/constants.dart';
import '../utils/strings_ru.dart';
import '../widgets/ui/scale_tap.dart';

/// Первый экран — выбор профильного предмета (крупная сетка, минимум текста).
class OnboardingFocusScreen extends StatelessWidget {
  const OnboardingFocusScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: embedded
          ? AppBar(
              title: const Text(Ru.onboardingEmbeddedTitle),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            )
          : null,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!embedded) ...[
                Text(
                  Ru.onboardingChoose,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                ),
                const SizedBox(height: 18),
              ],
              Expanded(
                child: GridView.builder(
                  physics: const BouncingScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.74,
                  ),
                  itemCount: kMainSubjectChoices.length,
                  itemBuilder: (context, i) {
                    final s = kMainSubjectChoices[i];
                    return _KinopoiskSubjectCard(
                      subject: s,
                      paletteIndex: i,
                      onTap: () async {
                        await context.read<MainSubjectNotifier>().setFocusSubject(s.id);
                        if (!context.mounted) return;
                        if (embedded) {
                          Navigator.of(context).pop();
                        }
                      },
                    );
                  },
                ),
              ),
              if (!embedded)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    Ru.onboardingFooter,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurface.withValues(alpha: 0.5),
                        ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KinopoiskSubjectCard extends StatelessWidget {
  const _KinopoiskSubjectCard({
    required this.subject,
    required this.paletteIndex,
    required this.onTap,
  });

  final Subject subject;
  final int paletteIndex;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final a = BlockPalette.at(paletteIndex);
    final b = BlockPalette.at(paletteIndex + 1);

    return ScaleTap(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.alphaBlend(a.withValues(alpha: 0.22), scheme.surface),
              Color.alphaBlend(b.withValues(alpha: 0.12), scheme.surface),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: scheme.brightness == Brightness.dark ? 0.18 : 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(subject.icon, color: a, size: 46),
            const SizedBox(height: 14),
            Text(
              subject.name,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
