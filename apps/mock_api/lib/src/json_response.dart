import 'dart:convert';

import 'package:shelf/shelf.dart';

Response jsonResponse(int statusCode, Map<String, Object?> body) => Response(
  statusCode,
  body: jsonEncode(body),
  headers: const <String, String>{'content-type': 'application/json'},
);

Response errorResponse(
  int statusCode,
  String code,
  String detail, {
  Map<String, Object?> extra = const <String, Object?>{},
}) => jsonResponse(statusCode, <String, Object?>{
  'code': code,
  'detail': detail,
  ...extra,
});
