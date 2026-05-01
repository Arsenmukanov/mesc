import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_providers.dart';
import '../utils/constants.dart';
import '../utils/strings_ru.dart';
import '../widgets/ui/surface_card.dart';
import 'onboarding_focus_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  int _modeSegment(ThemeMode m) => switch (m) {
        ThemeMode.system => 0,
        ThemeMode.light => 1,
        ThemeMode.dark => 2,
      };

  ThemeMode _modeFromSegment(Set<int> selection) {
    final v = selection.first;
    return switch (v) {
      1 => ThemeMode.light,
      2 => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final auth = context.watch<AuthProvider>();
    final theme = context.watch<ThemeNotifier>();
    final main = context.watch<MainSubjectNotifier>();
    final stem = main.stemSubject;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
          sliver: SliverToBoxAdapter(
            child: Text(
              Ru.settingsTitle,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
          sliver: SliverToBoxAdapter(
            child: SurfaceCard(
              radius: 12,
              showBorder: false,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(kAppTitle, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    auth.email ?? Ru.signedIn,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: _SettingsSectionTitle(label: Ru.settingsFocusSection)),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: SurfaceCard(
              radius: 12,
              showBorder: false,
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: Icon(stem.icon, color: stem.accentColor),
                title: const Text(Ru.settingsFocusTileTitle),
                subtitle: Text(stem.name),
                trailing: Icon(Icons.chevron_right_rounded, color: scheme.secondary),
                onTap: () {
                  Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      fullscreenDialog: true,
                      builder: (_) => const OnboardingFocusScreen(embedded: true),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 18)),
        const SliverToBoxAdapter(child: _SettingsSectionTitle(label: Ru.settingsAppearance)),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: SurfaceCard(
              radius: 12,
              showBorder: false,
              padding: const EdgeInsets.all(12),
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text(Ru.themeSystem)),
                  ButtonSegment(value: 1, label: Text(Ru.themeLight)),
                  ButtonSegment(value: 2, label: Text(Ru.themeDark)),
                ],
                selected: {_modeSegment(theme.mode)},
                onSelectionChanged: (s) => theme.setMode(_modeFromSegment(s)),
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 18)),
        const SliverToBoxAdapter(child: _SettingsSectionTitle(label: Ru.settingsAccount)),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: SurfaceCard(
              radius: 12,
              showBorder: false,
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: Icon(Icons.logout_rounded, color: scheme.error),
                title: Text(Ru.signOut, style: TextStyle(color: scheme.error, fontWeight: FontWeight.w600)),
                onTap: auth.signOut,
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 28)),
      ],
    );
  }
}

class _SettingsSectionTitle extends StatelessWidget {
  const _SettingsSectionTitle({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}
