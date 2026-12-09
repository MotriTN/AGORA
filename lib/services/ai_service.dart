import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/club.dart';
import '../models/event.dart';
import '../utils/format.dart';

class AiException implements Exception {
  final String message;
  const AiException(this.message);

  @override
  String toString() => message;
}

/// One chat turn (user or model).
class AiMessage {
  final bool fromUser;
  final String text;
  const AiMessage({required this.fromUser, required this.text});
}

/// Gemini API (REST generateContent). The key comes from
/// --dart-define-from-file=env.json and is never committed.
class AiService {
  static const _apiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const _model = String.fromEnvironment('GEMINI_MODEL', defaultValue: 'gemini-3.5-flash-lite');

  static bool get isConfigured => _apiKey.isNotEmpty;

  static const notConfiguredMessage =
      'IA non configurée : lancez l\'app avec --dart-define-from-file=env.json (voir README).';

  static Future<String> generate({
    required String system,
    required List<AiMessage> messages,
    bool json = false,
  }) async {
    if (!isConfigured) throw const AiException(notConfiguredMessage);

    final uri = Uri.https('generativelanguage.googleapis.com', '/v1beta/models/$_model:generateContent');
    final body = {
      'systemInstruction': {
        'parts': [
          {'text': system}
        ]
      },
      'contents': [
        for (final m in messages)
          {
            'role': m.fromUser ? 'user' : 'model',
            'parts': [
              {'text': m.text}
            ],
          }
      ],
      if (json) 'generationConfig': {'responseMimeType': 'application/json'},
    };

    final http.Response res;
    try {
      res = await http
          .post(uri,
              headers: {'Content-Type': 'application/json', 'x-goog-api-key': _apiKey},
              body: jsonEncode(body))
          .timeout(const Duration(seconds: 30));
    } catch (_) {
      throw const AiException('Pas de connexion au service IA. Vérifiez Internet et réessayez.');
    }
    if (res.statusCode == 429) {
      throw const AiException('Trop de demandes à l\'IA. Patientez une minute.');
    }
    if (res.statusCode != 200) {
      throw AiException('Le service IA a répondu ${res.statusCode}. Réessayez plus tard.');
    }

    final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final candidates = data['candidates'] as List<dynamic>? ?? const [];
    final parts = candidates.isEmpty ? const [] : (candidates.first['content']?['parts'] as List<dynamic>? ?? const []);
    final text = parts.map((p) => (p as Map<String, dynamic>)['text'] as String? ?? '').join().trim();
    if (text.isEmpty) throw const AiException('L\'IA n\'a pas renvoyé de réponse.');
    return text;
  }

  /// Organizer: drafts a French event description.
  static Future<String> writeDescription({
    required String title,
    required EventCategory category,
    required Club club,
    required DateTime dateTime,
    required bool isOnline,
    required String venue,
    required String notes,
  }) {
    return generate(
      system: 'Tu rédiges des descriptions d\'événements étudiants pour l\'application Agora (ESCS, Sfax). '
          'Écris en français, ton chaleureux et clair, 60 à 90 mots, un seul paragraphe, sans titre, '
          'sans emoji, sans inventer de prix, d\'intervenants ou de chiffres absents des notes.',
      messages: [
        AiMessage(
          fromUser: true,
          text: 'Club : ${club.name}\n'
              'Titre : $title\n'
              'Catégorie : ${category.label}\n'
              'Date : ${formatDateTime(dateTime)}\n'
              'Format : ${isOnline ? 'en ligne' : 'présentiel, lieu : $venue'}\n'
              'Notes de l\'organisateur : ${notes.isEmpty ? '(aucune)' : notes}',
        ),
      ],
    );
  }

  /// Student assistant: answers only from the events catalog.
  static Future<String> askAssistant({
    required List<Event> events,
    required Club Function(String id) clubOf,
    required List<AiMessage> history,
  }) {
    final catalog = events.map((e) {
      final club = clubOf(e.clubId);
      return '- "${e.title}" | ${club.shortName} | ${e.category.label} | ${formatDateTime(e.dateTime)} | '
          '${e.isOnline ? 'en ligne' : e.venueName} | ${e.capacity} places | tags: ${e.tags.join(', ')} | '
          '${e.description}';
    }).join('\n');

    return generate(
      system: 'Tu es l\'assistant de l\'application Agora, la vie associative de l\'ESCS. '
          'Nous sommes le ${formatDate(DateTime.now())}. '
          'Réponds en français, en 2 à 5 phrases, uniquement à partir de la liste d\'événements ci-dessous. '
          'Cite les titres exacts entre guillemets. Si aucun événement ne correspond, dis-le simplement '
          'et propose une alternative de la liste. N\'invente jamais d\'événement, de date ou de lieu.\n\n'
          'Événements :\n$catalog',
      messages: history,
    );
  }

  /// Poster scan: turns OCR text into form fields (JSON).
  static Future<Map<String, dynamic>> parsePoster(String ocrText) async {
    final raw = await generate(
      json: true,
      system: 'Tu extrais les informations d\'une affiche d\'événement à partir de son texte OCR (souvent bruité). '
          'Réponds uniquement en JSON avec les clés : title (string), description (string, 1 à 3 phrases en '
          'français), category (une valeur parmi tech, culture, sport, humanitaire, carriere), '
          'date (AAAA-MM-JJ ou null), time (HH:MM ou null), venue (string ou null), isOnline (bool), '
          'onlineUrl (string ou null). Mets null si une information est absente.',
      messages: [AiMessage(fromUser: true, text: ocrText)],
    );
    final cleaned = raw.replaceAll(RegExp(r'^```(json)?|```$', multiLine: true), '').trim();
    return jsonDecode(cleaned) as Map<String, dynamic>;
  }
}
