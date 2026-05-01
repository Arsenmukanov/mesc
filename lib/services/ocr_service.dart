import 'dart:async';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// On-device OCR via ML Kit (Latin script model — Cyrillic-heavy answers may work better typed).
class OcrService {
  final TextRecognizer _recognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  Future<String> recognizeFromFile(String absolutePath) async {
    final input = InputImage.fromFilePath(absolutePath);
    final recognized = await _recognizer.processImage(input);
    final buffer = StringBuffer();
    for (final b in recognized.blocks) {
      for (final line in b.lines) {
        buffer.writeln(line.text);
      }
    }
    return buffer.toString().trim();
  }

  void dispose() {
    unawaited(_recognizer.close());
  }
}
