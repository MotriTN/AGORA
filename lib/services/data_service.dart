import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/club.dart';
import '../models/event.dart';

/// Loads the local demo data (no network).
class DataService {
  static Future<List<dynamic>> _readJson(String path) async =>
      jsonDecode(await rootBundle.loadString(path)) as List<dynamic>;

  static Future<List<Club>> loadClubs() async => (await _readJson('assets/data/clubs.json'))
      .map((e) => Club.fromJson(e as Map<String, dynamic>))
      .toList();

  static Future<List<Event>> loadEvents() async => (await _readJson('assets/data/events.json'))
      .map((e) => Event.fromJson(e as Map<String, dynamic>))
      .toList();
}
