abstract final class UrlStrings {
  static const String login = '/auth/token';
  static const String refreshToken = '/auth/refresh';
  static const String leads = '/leads';

  static String lead(String id) => '$leads/$id';

  static bool isAuthPath(String path) => path == login || path == refreshToken;
}
