import 'package:material_ui/material_ui.dart';

import '../models/club.dart';
import '../models/event.dart';
import '../models/registration.dart';
import '../models/user_role.dart';
import 'data_service.dart';

/// Shared, reactive app state. Screens listen with ListenableBuilder.
class AppState extends ChangeNotifier {
  List<Club> clubs = [];
  final List<Event> _events = [];
  final Set<String> _favoriteIds = {};
  final List<Registration> _registrations = [];

  UserRole role = UserRole.student;
  ThemeMode themeMode = ThemeMode.light;
  String managedClubId = 'ieee';

  Future<void> load() async {
    clubs = await DataService.loadClubs();
    _events
      ..clear()
      ..addAll(await DataService.loadEvents());
  }

  // Events
  List<Event> get events => [..._events]..sort((a, b) => a.dateTime.compareTo(b.dateTime));

  List<Event> eventsOfClub(String clubId) => events.where((e) => e.clubId == clubId).toList();

  Event? eventById(String id) {
    for (final e in _events) {
      if (e.id == id) return e;
    }
    return null;
  }

  Club clubById(String id) => clubs.firstWhere((c) => c.id == id);

  Club get managedClub => clubById(managedClubId);

  /// Adds the event, or replaces it if the id already exists.
  void saveEvent(Event event) {
    final i = _events.indexWhere((e) => e.id == event.id);
    if (i == -1) {
      _events.add(event);
    } else {
      _events[i] = event;
    }
    notifyListeners();
  }

  /// Removes the event and returns its index so it can be restored (Undo).
  int removeEvent(Event event) {
    final i = _events.indexWhere((e) => e.id == event.id);
    if (i != -1) _events.removeAt(i);
    // Favorites are kept: `favorites` only lists existing events, so an
    // undone deletion gets its heart back.
    notifyListeners();
    return i;
  }

  void restoreEvent(Event event, int index) {
    _events.insert(index.clamp(0, _events.length), event);
    notifyListeners();
  }

  // Favorites
  bool isFavorite(String eventId) => _favoriteIds.contains(eventId);

  /// Returns true if the event is now a favorite.
  bool toggleFavorite(String eventId) {
    final added = _favoriteIds.add(eventId);
    if (!added) _favoriteIds.remove(eventId);
    notifyListeners();
    return added;
  }

  List<Event> get favorites => events.where((e) => _favoriteIds.contains(e.id)).toList();

  // Registrations
  void addRegistration(Registration r) {
    _registrations.add(r);
    notifyListeners();
  }

  List<Registration> registrationsFor(String eventId) =>
      _registrations.where((r) => r.eventId == eventId).toList();

  int get registrationCount => _registrations.length;

  Set<String> get registeredEventIds => {for (final r in _registrations) r.eventId};

  bool isRegistered(String eventId) => _registrations.any((r) => r.eventId == eventId);

  // Settings
  void setRole(UserRole value) {
    role = value;
    notifyListeners();
  }

  void setDarkMode(bool dark) {
    themeMode = dark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void setManagedClub(String clubId) {
    managedClubId = clubId;
    notifyListeners();
  }

  String newId(String prefix) => '$prefix-${DateTime.now().microsecondsSinceEpoch}';
}

/// Single app-wide instance.
final appState = AppState();
