import 'package:material_ui/material_ui.dart';

enum EventCategory { tech, culture, sport, humanitaire, carriere }

extension EventCategoryInfo on EventCategory {
  String get label => switch (this) {
        EventCategory.tech => 'Tech',
        EventCategory.culture => 'Culture',
        EventCategory.sport => 'Sport',
        EventCategory.humanitaire => 'Humanitaire',
        EventCategory.carriere => 'Carrière',
      };

  IconData get icon => switch (this) {
        EventCategory.tech => Icons.memory,
        EventCategory.culture => Icons.theater_comedy,
        EventCategory.sport => Icons.sports_soccer,
        EventCategory.humanitaire => Icons.volunteer_activism,
        EventCategory.carriere => Icons.work_outline,
      };

  String get defaultImage => 'assets/images/event_$name.png';
}

class Event {
  final String id;
  final String clubId;
  final String title;
  final String description;
  final EventCategory category;
  final DateTime dateTime;
  final String venueName;
  final String venueQuery;
  final bool isOnline;
  final String? onlineUrl;
  final int capacity;
  final String imageAsset;
  final List<String> tags;

  const Event({
    required this.id,
    required this.clubId,
    required this.title,
    required this.description,
    required this.category,
    required this.dateTime,
    required this.venueName,
    required this.venueQuery,
    required this.isOnline,
    this.onlineUrl,
    required this.capacity,
    required this.imageAsset,
    this.tags = const [],
  });

  factory Event.fromJson(Map<String, dynamic> json) => Event(
        id: json['id'] as String,
        clubId: json['clubId'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        category: EventCategory.values.byName(json['category'] as String),
        dateTime: DateTime.parse(json['dateTime'] as String),
        venueName: json['venueName'] as String,
        venueQuery: json['venueQuery'] as String,
        isOnline: json['isOnline'] as bool? ?? false,
        onlineUrl: json['onlineUrl'] as String?,
        capacity: json['capacity'] as int,
        imageAsset: json['imageAsset'] as String,
        tags: (json['tags'] as List<dynamic>? ?? []).cast<String>(),
      );

  Event copyWith({
    String? id,
    String? title,
    String? description,
    EventCategory? category,
    DateTime? dateTime,
    String? venueName,
    String? venueQuery,
    bool? isOnline,
    String? onlineUrl,
    int? capacity,
    String? imageAsset,
    List<String>? tags,
  }) =>
      Event(
        id: id ?? this.id,
        clubId: clubId,
        title: title ?? this.title,
        description: description ?? this.description,
        category: category ?? this.category,
        dateTime: dateTime ?? this.dateTime,
        venueName: venueName ?? this.venueName,
        venueQuery: venueQuery ?? this.venueQuery,
        isOnline: isOnline ?? this.isOnline,
        onlineUrl: onlineUrl ?? this.onlineUrl,
        capacity: capacity ?? this.capacity,
        imageAsset: imageAsset ?? this.imageAsset,
        tags: tags ?? this.tags,
      );
}
