enum ParticipationType { participant, benevole }

extension ParticipationTypeLabel on ParticipationType {
  String get label => this == ParticipationType.participant ? 'Participant' : 'Bénévole';
}

class Registration {
  final String id;
  final String eventId;
  final String fullName;
  final String email;
  final String studyLevel;
  final ParticipationType participationType;
  final bool consent;
  final DateTime createdAt;

  const Registration({
    required this.id,
    required this.eventId,
    required this.fullName,
    required this.email,
    required this.studyLevel,
    required this.participationType,
    required this.consent,
    required this.createdAt,
  });
}
