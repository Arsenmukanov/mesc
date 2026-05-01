import 'package:flutter/material.dart';

import '../models/subject.dart';
import '../widgets/ui/scale_tap.dart';
import '../widgets/ui/surface_card.dart';

/// Плитка предмета: цвет можно задать через [tint], иначе используется акцент модели.
class SubjectHorizontalTile extends StatelessWidget {
  const SubjectHorizontalTile({
    super.key,
    required this.subject,
    required this.progress01,
    required this.onTap,
    this.fixedWidth,
    this.tint,
  });

  final Subject subject;
  final double progress01;
  final VoidCallback onTap;

  /// Явная ширина для горизонтальных списков; `null` — на всю ячейку сетки.
  final double? fixedWidth;

  /// Перекрывает цвет акцента предмета (динамическая палитра).
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = tint ?? subject.accentColor;
    final safe = progress01.clamp(0.0, 1.0);

    final inner = SurfaceCard(
      radius: 12,
      showBorder: false,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      backgroundColor: Color.alphaBlend(accent.withValues(alpha: 0.08), scheme.surface),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'subject_icon_${subject.id}',
            child: Icon(subject.icon, color: accent, size: 22),
          ),
          const SizedBox(height: 8),
          Text(
            subject.shortLabel,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Text(
              subject.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(height: 1.05),
            ),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: safe == 0 ? null : safe,
              minHeight: 4,
              backgroundColor: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
              valueColor: AlwaysStoppedAnimation<Color>(accent.withValues(alpha: 0.75)),
            ),
          ),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = fixedWidth ?? constraints.maxWidth;
        return SizedBox(
          width: w,
          height: 124,
          child: ScaleTap(
            onTap: onTap,
            child: inner,
          ),
        );
      },
    );
  }
}
