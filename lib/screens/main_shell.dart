import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_providers.dart';
import '../providers/streak_provider.dart';
import '../utils/block_palette.dart';
import '../utils/strings_ru.dart';
import 'ai_assistant_screen.dart';
import 'home_screen.dart';
import 'progress_screen.dart';
import 'settings_screen.dart';
import 'subjects_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _labels = [
    Ru.navHome,
    Ru.navSubjects,
    Ru.navAi,
    Ru.navProgress,
    Ru.navSettings,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<StreakNotifier>().applyDailyRollforward();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tabAccent = BlockPalette.at(_index);

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          HomeScreen(),
          SubjectsScreen(),
          AiAssistantScreen(),
          ProgressScreen(),
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          navigationBarTheme: NavigationBarThemeData(
            height: 56,
            elevation: 0,
            backgroundColor: scheme.surface,
            indicatorColor: tabAccent.withValues(alpha: 0.18),
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final on = states.contains(WidgetState.selected);
              return TextStyle(
                fontSize: 11,
                fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: 0.1,
                color: on ? tabAccent : scheme.secondary.withValues(alpha: 0.72),
              );
            }),
            iconTheme: WidgetStateProperty.resolveWith((states) {
              final on = states.contains(WidgetState.selected);
              return IconThemeData(
                color: on ? tabAccent : scheme.secondary.withValues(alpha: 0.62),
                size: 22,
              );
            }),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (v) => setState(() => _index = v),
          destinations: [
            NavigationDestination(
              icon: Icon(CupertinoIcons.house, semanticLabel: _labels[0]),
              selectedIcon: Icon(CupertinoIcons.house_fill, semanticLabel: _labels[0]),
              label: _labels[0],
            ),
            NavigationDestination(
              icon: Icon(CupertinoIcons.square_grid_2x2, semanticLabel: _labels[1]),
              selectedIcon: Icon(CupertinoIcons.square_grid_2x2_fill, semanticLabel: _labels[1]),
              label: _labels[1],
            ),
            NavigationDestination(
              icon: Icon(CupertinoIcons.chat_bubble_text, semanticLabel: _labels[2]),
              selectedIcon: Icon(CupertinoIcons.chat_bubble_text_fill, semanticLabel: _labels[2]),
              label: _labels[2],
            ),
            NavigationDestination(
              icon: Icon(CupertinoIcons.chart_bar_square, semanticLabel: _labels[3]),
              selectedIcon: Icon(CupertinoIcons.chart_bar_square_fill, semanticLabel: _labels[3]),
              label: _labels[3],
            ),
            NavigationDestination(
              icon: Icon(CupertinoIcons.settings, semanticLabel: _labels[4]),
              selectedIcon: Icon(CupertinoIcons.settings_solid, semanticLabel: _labels[4]),
              label: _labels[4],
            ),
          ],
        ),
      ),
    );
  }
}
