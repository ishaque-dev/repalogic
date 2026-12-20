abstract final class RouteStrings {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String leads = '/leads';

  static const String newLead = 'new';

  static const String lead = ':$leadId';
  static const String leadId = 'id';

  static const String newLeadPath = '$leads/$newLead';

  static String leadPath(String id) => '$leads/$id';
}

extension RouteStringName on String {
  String get routeName => startsWith('/') ? substring(1) : this;
}
