import 'dart:convert';

import 'package:core/core.dart';
import 'package:core_network/core_network.dart';
import 'package:flutter_test/flutter_test.dart';

String _token(Map<String, Object?> claims) {
  final String payload = base64Url
      .encode(utf8.encode(jsonEncode(claims)))
      .replaceAll('=', '');
  return 'header.$payload.signature';
}

void main() {
  test('reads the user and role', () {
    final SessionUserModel user = SessionUserModel.fromAccessToken(
      _token(<String, Object?>{
        'sub': 'manager',
        'email': 'manager@tyrios.test',
        'role': 'manager',
      }),
    );

    expect(user.userId, 'manager');
    expect(user.email, 'manager@tyrios.test');
    expect(user.role, UserRole.manager);
    expect(user.role.canCloseLeads, isTrue);
  });

  test('rejects an unknown role instead of guessing one', () {
    final String token = _token(<String, Object?>{
      'sub': 'x',
      'email': 'x@tyrios.test',
      'role': 'admin',
    });

    expect(
      () => SessionUserModel.fromAccessToken(token),
      throwsFormatException,
    );
  });

  test('rejects a token that is not a JWT', () {
    expect(
      () => SessionUserModel.fromAccessToken('abc'),
      throwsFormatException,
    );
  });
}
