import 'package:flutter/material.dart';

/// One MESC subject shown in the app (with distinct accent for UI).
class Subject {
  const Subject({
    required this.id,
    required this.name,
    required this.icon,
    required this.shortLabel,
    required this.accentColor,
  });

  final String id;
  final String name;
  final IconData icon;
  final String shortLabel;

  /// Accent for icons, progress, highlights — not full-screen fill.
  final Color accentColor;
}
