enum UserRole { student, organizer }

extension UserRoleLabel on UserRole {
  String get label => this == UserRole.student ? 'Étudiant' : 'Organisateur';
}
