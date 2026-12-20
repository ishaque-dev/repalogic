import 'dart:math';

import 'package:shelf/shelf.dart';

import 'json_response.dart';

Middleware failRandomly({required double rate, required Random random}) {
  return (Handler inner) => (Request request) {
    if (random.nextDouble() < rate) {
      return errorResponse(500, 'SERVER_ERROR', 'Simulated server error.');
    }
    return inner(request);
  };
}
