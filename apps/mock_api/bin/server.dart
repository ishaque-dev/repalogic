import 'dart:io';
import 'dart:math';

import 'package:mock_api/mock_api.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

Future<void> main() async {
  final Map<String, String> env = Platform.environment;
  final String host = env['HOST'] ?? '127.0.0.1';
  final int port = int.parse(env['PORT'] ?? '8080');
  final double failureRate = double.parse(env['FAILURE_RATE'] ?? '0.1');

  final Handler handler = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(failRandomly(rate: failureRate, random: Random()))
      .addHandler(MockApi(tokens: TokenService(), leads: LeadStore()).handler);

  final HttpServer server = await shelf_io.serve(handler, host, port);
  stdout.writeln(
    'Mock API on http://${server.address.host}:${server.port} '
    '(failure rate $failureRate)',
  );
}
