import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/event.dart';
import 'ai_service.dart';

/// Fields read from a poster; null when not found.
class PosterDraft {
  final String? title;
  final String? description;
  final EventCategory? category;
  final DateTime? date;
  final TimeOfDay? time;
  final String? venue;
  final bool? isOnline;
  final String? onlineUrl;
  final bool usedAi;

  const PosterDraft({
    this.title,
    this.description,
    this.category,
    this.date,
    this.time,
    this.venue,
    this.isOnline,
    this.onlineUrl,
    this.usedAi = false,
  });
}

/// Poster scan: camera/gallery (image_picker) -> on-device OCR (ML Kit)
/// -> fields (Gemini when configured, otherwise local rules).
class PosterScanService {
  /// Returns the recognized text, or null if the user cancelled.
  static Future<String?> pickAndRead(ImageSource source) async {
    final file = await ImagePicker().pickImage(source: source, maxWidth: 2000);
    if (file == null) return null;
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final result = await recognizer.processImage(InputImage.fromFilePath(file.path));
      return result.text;
    } finally {
      await recognizer.close();
    }
  }

  static Future<PosterDraft> toDraft(String text) async {
    if (AiService.isConfigured) {
      try {
        return _fromJson(await AiService.parsePoster(text));
      } on Exception {
        // Fall back to local rules below.
      }
    }
    return _fromRules(text);
  }

  static PosterDraft _fromJson(Map<String, dynamic> j) {
    String? str(String k) {
      final v = j[k];
      return v is String && v.trim().isNotEmpty ? v.trim() : null;
    }

    final category = EventCategory.values.where((c) => c.name == str('category')).firstOrNull;
    final date = str('date') == null ? null : DateTime.tryParse(str('date')!);
    final timeMatch = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(str('time') ?? '');
    return PosterDraft(
      title: str('title'),
      description: str('description'),
      category: category,
      date: date,
      time: timeMatch == null
          ? null
          : TimeOfDay(hour: int.parse(timeMatch.group(1)!), minute: int.parse(timeMatch.group(2)!)),
      venue: str('venue'),
      isOnline: j['isOnline'] is bool ? j['isOnline'] as bool : null,
      onlineUrl: str('onlineUrl'),
      usedAi: true,
    );
  }

  static PosterDraft _fromRules(String text) {
    final lines = text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
    if (lines.isEmpty) return const PosterDraft();

    DateTime? date;
    final d = RegExp(r'(\d{1,2})[/.-](\d{1,2})[/.-](\d{2,4})').firstMatch(text);
    if (d != null) {
      final year = int.parse(d.group(3)!);
      date = DateTime(year < 100 ? 2000 + year : year, int.parse(d.group(2)!), int.parse(d.group(1)!));
    }
    TimeOfDay? time;
    final t = RegExp(r'\b(\d{1,2})\s*[h:]\s*(\d{2})?\b', caseSensitive: false).firstMatch(text);
    if (t != null) {
      final h = int.parse(t.group(1)!);
      if (h < 24) time = TimeOfDay(hour: h, minute: int.tryParse(t.group(2) ?? '') ?? 0);
    }
    final url = RegExp(r'https?://\S+').firstMatch(text)?.group(0);

    return PosterDraft(
      title: lines.first,
      description: lines.skip(1).take(6).join(' '),
      date: date,
      time: time,
      isOnline: url != null ? true : null,
      onlineUrl: url,
    );
  }
}
