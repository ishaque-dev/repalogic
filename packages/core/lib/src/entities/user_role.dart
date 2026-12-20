enum UserRole {
  rep,
  manager;

  bool get canCloseLeads => this == UserRole.manager;

  bool get canEditTeamLeads => this == UserRole.manager;
}
