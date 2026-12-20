abstract final class AppStrings {
  static const String appName = 'TYRIOS Field Sales Lite';
  static const String appNameDev = 'TYRIOS Field Sales Dev';

  static const String confirm = 'Confirm';
  static const String cancel = 'Cancel';
  static const String save = 'Save';
  static const String retry = 'Try again';

  // Login and session
  static const String email = 'Email';
  static const String emailHint = 'name@company.com';
  static const String password = 'Password';
  static const String passwordHint = 'Your password';
  static const String signIn = 'Sign in';
  static const String signInSubtitle = 'Sign in to see your leads.';
  static const String signOut = 'Sign out';

  // Leads
  static const String myLeads = 'My leads';
  static const String teamLeads = 'Team leads';
  static const String newLead = 'New lead';
  static const String editLead = 'Edit lead';
  static const String searchLeads = 'Search by name';
  static const String noLeads = 'No leads yet';
  static const String noLeadsFound = 'No leads match your search';
  static const String leadSaved = 'Lead saved';
  static const String leadName = 'Name';
  static const String leadNameHint = 'Customer name';
  static const String leadCompany = 'Company';
  static const String leadCompanyHint = 'Shop or business';
  static const String leadPhone = 'Mobile number';
  static const String leadPhoneHint = '98765 43210';
  static const String leadStatus = 'Status';
  static const String statusNew = 'New';
  static const String statusContacted = 'Contacted';
  static const String statusQualified = 'Qualified';
  static const String statusWon = 'Won';
  static const String statusLost = 'Lost';

  // Offline and sync
  static const String offline = 'Offline';
  static const String offlineMessage = 'Offline. Showing saved leads.';
  static const String waitingToSync = 'Waiting to sync';
  static const String unsentChangesTitle = 'Unsent changes';

  static String changesWaiting(int count) => count == 1
      ? '1 change waiting to sync'
      : '$count changes waiting to sync';

  static String signOutLosesChanges(int count) =>
      '${changesWaiting(count)}. Signing out deletes '
      '${count == 1 ? 'it' : 'them'}.';

  static String syncConflicts(List<String> names) =>
      'Changed by someone else, so your edit was not saved: '
      '${names.join(', ')}';

  static String syncRejected(List<String> names) =>
      'The server did not accept your change: ${names.join(', ')}';
}
