import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:core_network/core_network.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

const AuthTokensEntity _oldTokens = AuthTokensEntity(
  accessToken: 'old-access',
  refreshToken: 'old-refresh',
);

class _FakeTokenRepository implements ITokenRepository {
  AuthTokensEntity? tokens = _oldTokens;

  @override
  Future<AuthTokensEntity?> getTokens() async => tokens;

  @override
  Future<void> saveTokens(AuthTokensEntity tokens) async =>
      this.tokens = tokens;

  @override
  Future<void> clearTokens() async => tokens = null;
}

class _FakeServer implements HttpClientAdapter {
  int refreshCalls = 0;
  int leadCalls = 0;
  int refreshStatus = 200;
  bool acceptsNewToken = true;

  void Function()? duringRefresh;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == UrlStrings.refreshToken) {
      refreshCalls++;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      duringRefresh?.call();
      return _json(refreshStatus, <String, Object?>{
        'accessToken': 'new-access',
        'refreshToken': 'new-refresh',
      });
    }
    leadCalls++;
    final bool accepted =
        acceptsNewToken &&
        options.headers['Authorization'] == 'Bearer new-access';
    return _json(accepted ? 200 : 401, const <String, Object?>{});
  }

  ResponseBody _json(int status, Map<String, Object?> body) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}

void main() {
  late _FakeServer server;
  late _FakeTokenRepository tokenRepository;
  late Dio dio;
  late int sessionsExpired;

  setUp(() {
    server = _FakeServer();
    tokenRepository = _FakeTokenRepository();
    sessionsExpired = 0;

    final SessionExpiryNotifier notifier = SessionExpiryNotifier();
    final StreamSubscription<void> subscription = notifier.sessionExpired
        .listen((_) => sessionsExpired++);
    addTearDown(subscription.cancel);

    final BaseOptions options = BaseOptions(baseUrl: 'http://api.test');
    dio = Dio(options)..httpClientAdapter = server;
    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        refreshDio: Dio(options)..httpClientAdapter = server,
        tokenRepository: tokenRepository,
        sessionExpiryNotifier: notifier,
      ),
    );
  });

  Future<int?> getLeads() async {
    try {
      return (await dio.get<Object?>(UrlStrings.leads)).statusCode;
    } on DioException catch (error) {
      return error.response?.statusCode;
    }
  }

  test('a 401 refreshes the tokens and retries the request', () async {
    expect(await getLeads(), 200);
    expect(server.refreshCalls, 1);
    expect(server.leadCalls, 2);
    expect(tokenRepository.tokens?.refreshToken, 'new-refresh');
  });

  test('requests that fail together share one refresh', () async {
    final List<int?> statuses = await Future.wait(<Future<int?>>[
      for (int i = 0; i < 5; i++) getLeads(),
    ]);

    expect(statuses, everyElement(200));
    expect(server.refreshCalls, 1);
  });

  test('a rejected refresh signs the user out once', () async {
    server.refreshStatus = 401;

    final List<int?> statuses = await Future.wait(<Future<int?>>[
      getLeads(),
      getLeads(),
    ]);

    expect(statuses, everyElement(401));
    expect(tokenRepository.tokens, isNull);
    expect(sessionsExpired, 1);
  });

  test('a server error during the refresh keeps the session', () async {
    server.refreshStatus = 500;

    expect(await getLeads(), 500);
    expect(tokenRepository.tokens, _oldTokens);
    expect(sessionsExpired, 0);

    server.refreshStatus = 200;
    expect(await getLeads(), 200);
  });

  test('a request is retried only once', () async {
    server.acceptsNewToken = false;

    expect(await getLeads(), 401);
    expect(server.leadCalls, 2);
    expect(server.refreshCalls, 1);
  });

  test('signing out during a refresh stays signed out', () async {
    server.duringRefresh = () => tokenRepository.tokens = null;

    expect(await getLeads(), 401);
    expect(tokenRepository.tokens, isNull);
  });
}
