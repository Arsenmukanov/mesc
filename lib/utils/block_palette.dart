import 'package:flutter/material.dart';

/// Динамическая палитра блоков (не привязана жёстко к одному предмету).
abstract final class BlockPalette {
  static const List<Color> colors = [
    Color(0xFF2563EB),
    Color(0xFF16A34A),
    Color(0xFFEA580C),
    Color(0xFF7C3AED),
    Color(0xFF0891B2),
  ];

  static Color at(int i) => colors[i % colors.length];

  static Color forSubjectId(String id) {
    var h = 0;
    for (final c in id.codeUnits) {
      h = (h * 31 + c) & 0x7FFFFFFF;
    }
    return colors[h % colors.length];
  }
}
