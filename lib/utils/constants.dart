import 'package:flutter/material.dart';

import '../models/subject.dart';

/// Application title shown in MaterialApp.
const String kAppTitle = 'MESC AI Подготовка';

const String kPrefsUsersMap = 'auth_users_map_v1';
const String kPrefsSessionEmail = 'auth_session_email_v1';
const String kPrefsThemeMode = 'theme_mode_v1';

/// Primary STEM focus (first launch) — one of [kMainSubjectPickIds].
const String kPrefsMainSubjectFocus = 'main_subject_focus_v2';

/// Last opened subject (Continue learning).
const String kPrefsLastOpenedSubject = 'last_opened_subject_v1';

/// Learning streak (days in a row opening the app after login).
const String kPrefsStreakCount = 'learning_streak_days_v1';
const String kPrefsStreakLastDay = 'learning_streak_last_day_v1';

const String kOpenAiApiKey = String.fromEnvironment(
  'OPENAI_API_KEY',
  defaultValue: '',
);

const String kOpenAiModel = String.fromEnvironment(
  'OPENAI_MODEL',
  defaultValue: 'gpt-4o-mini',
);

/// Allowed IDs for the first-launch focus picker.
const Set<String> kMainSubjectPickIds = {
  'informatics',
  'physics',
  'chemistry',
  'biology',
};

/// MESC exam date (local): May 20 — UI shows countdown.
final DateTime kMescExamDate = DateTime(DateTime.now().year, 5, 20, 23, 59, 59);

final List<Subject> kSubjects = [
  Subject(
    id: 'kazakh',
    name: 'Казахский язык',
    shortLabel: 'КАЗ',
    icon: Icons.translate_rounded,
    accentColor: Color(0xFFEA580C),
  ),
  Subject(
    id: 'russian',
    name: 'Русский язык',
    shortLabel: 'РУС',
    icon: Icons.menu_book_rounded,
    accentColor: Color(0xFFDC2626),
  ),
  Subject(
    id: 'mathematics',
    name: 'Математика',
    shortLabel: 'МАТ',
    icon: Icons.calculate_rounded,
    accentColor: Color(0xFF2563EB),
  ),
  Subject(
    id: 'physics',
    name: 'Физика',
    shortLabel: 'ФИЗ',
    icon: Icons.bubble_chart_rounded,
    accentColor: Color(0xFF7C3AED),
  ),
  Subject(
    id: 'chemistry',
    name: 'Химия',
    shortLabel: 'ХИМ',
    icon: Icons.science_rounded,
    accentColor: Color(0xFF16A34A),
  ),
  Subject(
    id: 'biology',
    name: 'Биология',
    shortLabel: 'БИО',
    icon: Icons.eco_rounded,
    accentColor: Color(0xFF0D9488),
  ),
  Subject(
    id: 'informatics',
    name: 'Информатика',
    shortLabel: 'ИНФ',
    icon: Icons.code_rounded,
    accentColor: Color(0xFF0891B2),
  ),
  Subject(
    id: 'history_kz',
    name: 'История Казахстана',
    shortLabel: 'ИСТ',
    icon: Icons.public_rounded,
    accentColor: Color(0xFF92400E),
  ),
];

/// Order on onboarding: Informatics → Physics → Chemistry → Biology.
final List<Subject> kMainSubjectChoices = [
  kSubjects.firstWhere((s) => s.id == 'informatics'),
  kSubjects.firstWhere((s) => s.id == 'physics'),
  kSubjects.firstWhere((s) => s.id == 'chemistry'),
  kSubjects.firstWhere((s) => s.id == 'biology'),
];

Subject? subjectById(String id) {
  try {
    return kSubjects.firstWhere((s) => s.id == id);
  } catch (_) {
    return null;
  }
}

/// Предметы на вкладке «Предметы»: только профиль + казахский, русский, история.
List<Subject> subjectsVisibleForProfile(String focusId) {
  final stem = subjectById(focusId);
  if (stem == null) return [];
  const extraIds = ['kazakh', 'russian', 'history_kz'];
  final extras = extraIds.map(subjectById).whereType<Subject>().toList();
  return [stem, ...extras];
}

/// Home rail: chosen focus subject first when present in catalog.
List<Subject> subjectsOrderedForHome(String? focusId) {
  final copy = List<Subject>.from(kSubjects);
  if (focusId != null) {
    final idx = copy.indexWhere((s) => s.id == focusId);
    if (idx > 0) {
      final s = copy.removeAt(idx);
      copy.insert(0, s);
    }
  }
  return copy;
}
