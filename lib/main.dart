import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/app_providers.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_focus_screen.dart';
import 'services/ai_cache_service.dart';
import 'services/ai_service.dart';
import 'services/cached_ai_service.dart';
import 'services/mistake_storage_service.dart';
import 'services/ocr_service.dart';
import 'services/progress_service.dart';
import 'services/theory_repository.dart';
import 'theme/app_theme.dart';
import 'utils/constants.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(MescBootstrap(prefs: prefs));
}

/// Wires services into the widget tree (demo-friendly locals).
class MescBootstrap extends StatelessWidget {
  const MescBootstrap({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(prefs)),
        ChangeNotifierProvider(create: (_) => ThemeNotifier(prefs)),
        ChangeNotifierProvider(create: (_) => MainSubjectNotifier(prefs)),
        ChangeNotifierProvider(create: (_) => SessionHintsNotifier(prefs)),
        ChangeNotifierProvider(create: (_) => StreakNotifier(prefs)),
        Provider(create: (_) => AiService(), dispose: (_, s) => s.dispose()),
        Provider(create: (_) => AiCacheService(prefs)),
        ProxyProvider2<AiService, AiCacheService, CachedAiService>(
          update: (context, ai, cache, previous) =>
              CachedAiService(remote: ai, cache: cache),
        ),
        ChangeNotifierProvider(
          create: (_) {
            final n = ProgressNotifier(ProgressService(prefs));
            unawaited(n.load());
            return n;
          },
        ),
        Provider(create: (_) => OcrService(), dispose: (_, s) => s.dispose()),
        Provider(create: (_) => MistakeStorageService(prefs)),
        Provider(create: (_) => TheoryRepository()),
      ],
      child: const MescApp(),
    );
  }
}

class MescApp extends StatelessWidget {
  const MescApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeNotifier = context.watch<ThemeNotifier>();
    final auth = context.watch<AuthProvider>();

    return MaterialApp(
      title: kAppTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeNotifier.mode,
      home: _RootGate(auth: auth),
    );
  }
}

class _RootGate extends StatelessWidget {
  const _RootGate({required this.auth});

  final AuthProvider auth;

  @override
  Widget build(BuildContext context) {
    if (!auth.isSignedIn) return const LoginScreen();
    final main = context.watch<MainSubjectNotifier>();
    if (!main.hasFocus) return const OnboardingFocusScreen();
    return const MainShell();
  }
}
