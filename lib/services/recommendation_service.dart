import '../models/event.dart';
import 'app_state.dart';

class Recommendation {
  final Event event;
  final String reason;
  const Recommendation(this.event, this.reason);
}

/// "Pour toi": on-device, content-based recommendations built from the
/// student's favorites and registrations (category, club, shared tags).
class RecommendationService {
  static List<Recommendation> forYou(AppState state, {int limit = 5}) {
    final likedIds = {...state.favorites.map((e) => e.id), ...state.registeredEventIds};
    if (likedIds.isEmpty) return const [];

    final liked = state.events.where((e) => likedIds.contains(e.id)).toList();
    final categoryWeight = <EventCategory, double>{};
    final clubWeight = <String, double>{};
    final tagWeight = <String, double>{};
    for (final e in liked) {
      categoryWeight[e.category] = (categoryWeight[e.category] ?? 0) + 2;
      clubWeight[e.clubId] = (clubWeight[e.clubId] ?? 0) + 1.5;
      for (final t in e.tags) {
        tagWeight[t.toLowerCase()] = (tagWeight[t.toLowerCase()] ?? 0) + 1;
      }
    }

    final now = DateTime.now();
    final scored = <(Event, double, String)>[];
    for (final e in state.events) {
      if (likedIds.contains(e.id) || e.dateTime.isBefore(now)) continue;

      final byCategory = categoryWeight[e.category] ?? 0;
      final byClub = clubWeight[e.clubId] ?? 0;
      final sharedTags = e.tags.where((t) => tagWeight.containsKey(t.toLowerCase())).toList();
      final byTags = sharedTags.fold<double>(0, (s, t) => s + tagWeight[t.toLowerCase()]! * 0.75);
      final daysAway = e.dateTime.difference(now).inDays;
      final soon = daysAway <= 30 ? 0.5 : 0.0;
      final score = byCategory + byClub + byTags + soon;
      if (score < 1) continue;

      final String reason;
      if (byCategory >= byClub && byCategory >= byTags) {
        reason = 'Tu aimes les événements ${e.category.label}';
      } else if (byClub >= byTags) {
        reason = 'Tu suis ${state.clubById(e.clubId).shortName}';
      } else {
        reason = 'Proche de tes centres d\'intérêt : #${sharedTags.first}';
      }
      scored.add((e, score, reason));
    }

    scored.sort((a, b) => b.$2.compareTo(a.$2));
    return [for (final s in scored.take(limit)) Recommendation(s.$1, s.$3)];
  }
}
