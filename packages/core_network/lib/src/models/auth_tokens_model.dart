import 'package:core/core.dart';

import '../api_strings.dart';

class AuthTokensModel {
  final String accessToken;
  final String refreshToken;

  const AuthTokensModel({
    required this.accessToken,
    required this.refreshToken,
  });

  factory AuthTokensModel.fromJson(Map<String, Object?>? json) {
    if (json case {
      ApiStrings.accessToken: final String accessToken,
      ApiStrings.refreshToken: final String refreshToken,
    }) {
      return AuthTokensModel(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
    }
    throw const FormatException('The token response is missing a token.');
  }

  AuthTokensEntity toEntity() =>
      AuthTokensEntity(accessToken: accessToken, refreshToken: refreshToken);
}
