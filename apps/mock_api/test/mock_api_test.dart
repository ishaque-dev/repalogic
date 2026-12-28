import 'dart:convert';

import 'package:mock_api/mock_api.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

typedef _Json = Map<String, Object?>;

const String _rep1Lead = '00000000-0000-4000-8000-000000000001';
const String _rep2Lead = '00000000-0000-4000-8000-000000000002';

void main() {
  late Handler api;

  setUp(() {
    api = MockApi(tokens: TokenService(), leads: LeadStore()).handler;
  });

  Future<(int, _Json)> send(
    String method,
    String path, {
    _Json? body,
    String? token,
  }) async {
    final Response response = await api(
      Request(
        method,
        Uri.parse('http://localhost$path'),
        body: body == null ? null : jsonEncode(body),
        headers: <String, String>{
          if (token != null) 'authorization': 'Bearer $token',
        },
      ),
    );
    final Object? json = jsonDecode(await response.readAsString());
    return (response.statusCode, json! as _Json);
  }

  Future<String> signIn(String user, {String token = 'accessToken'}) async {
    final (int _, _Json body) = await send(
      'POST',
      '/auth/token',
      body: <String, Object?>{
        'email': '$user@tyrios.test',
        'password': mockPassword,
      },
    );
    return body[token]! as String;
  }

  _Json newLead({String status = 'new'}) => <String, Object?>{
    'id': 'a-new-id',
    'name': 'Test Lead',
    'company': 'Test Company',
    'phone': '+919000000099',
    'status': status,
  };

  test('refuses a wrong password', () async {
    final (int status, _Json _) = await send(
      'POST',
      '/auth/token',
      body: <String, Object?>{'email': 'rep1@tyrios.test', 'password': 'no'},
    );
    expect(status, 401);
  });

  test('refuses an expired access token', () async {
    final Map<String, Object?> tokens = TokenService(
      accessLifetime: const Duration(seconds: -1),
    ).issue(mockUsers.first);
    final (int status, _Json _) = await send(
      'GET',
      '/leads',
      token: tokens['accessToken']! as String,
    );
    expect(status, 401);
  });

  test('refreshes with a refresh token but not an access token', () async {
    Future<int> refreshWith(String token) async {
      final (int status, _Json _) = await send(
        'POST',
        '/auth/refresh',
        body: <String, Object?>{'refreshToken': token},
      );
      return status;
    }

    expect(await refreshWith(await signIn('rep1', token: 'refreshToken')), 200);
    expect(await refreshWith(await signIn('rep1')), 401);
  });

  test('a rep gets only their own leads', () async {
    final (int _, _Json body) = await send(
      'GET',
      '/leads',
      token: await signIn('rep1'),
    );
    final List<Object?> leads = body['data']! as List<Object?>;
    expect(leads, hasLength(15));
    expect(leads, everyElement(containsPair('assignedTo', 'rep1')));
  });

  test('a manager pages through the whole team', () async {
    final String token = await signIn('manager');
    final (int _, _Json first) = await send('GET', '/leads', token: token);
    final (int _, _Json second) = await send(
      'GET',
      '/leads?page=2',
      token: token,
    );
    expect(first['data'], hasLength(20));
    expect(second['data'], hasLength(10));
    expect(first['pagination'], containsPair('total', 30));
  });

  test('searches by name', () async {
    final (int _, _Json body) = await send(
      'GET',
      '/leads?q=gowda',
      token: await signIn('manager'),
    );
    expect(body['data'], hasLength(2));
  });

  test('repeating a create returns the same lead', () async {
    final String token = await signIn('rep1');
    final (int first, _Json created) = await send(
      'POST',
      '/leads',
      body: newLead(),
      token: token,
    );
    final (int second, _Json repeated) = await send(
      'POST',
      '/leads',
      body: newLead(),
      token: token,
    );
    expect(first, 201);
    expect(second, 200);
    expect(repeated, created);
  });

  test('a stale version gets a 409 with the current lead', () async {
    final String token = await signIn('rep1');
    Future<(int, _Json)> edit(String name) => send(
      'PATCH',
      '/leads/$_rep1Lead',
      body: <String, Object?>{'version': 1, 'name': name},
      token: token,
    );

    final (int first, _Json _) = await edit('First');
    final (int second, _Json conflict) = await edit('Second');
    expect(first, 200);
    expect(second, 409);
    expect(conflict['lead'], containsPair('name', 'First'));
    expect(conflict['lead'], containsPair('version', 2));
  });

  test('only a manager can close a lead', () async {
    Future<int> close(String user) async {
      final (int status, _Json _) = await send(
        'PATCH',
        '/leads/$_rep1Lead',
        body: <String, Object?>{'version': 1, 'status': 'won'},
        token: await signIn(user),
      );
      return status;
    }

    expect(await close('rep1'), 403);
    expect(await close('manager'), 200);
    final (int created, _Json _) = await send(
      'POST',
      '/leads',
      body: newLead(status: 'won'),
      token: await signIn('rep1'),
    );
    expect(created, 403);
  });

  test('only a manager can reopen a closed lead', () async {
    Future<int> edit(
      String user, {
      required int version,
      required String status,
    }) async {
      final (int code, _Json _) = await send(
        'PATCH',
        '/leads/$_rep1Lead',
        body: <String, Object?>{'version': version, 'status': status},
        token: await signIn(user),
      );
      return code;
    }

    expect(await edit('manager', version: 1, status: 'won'), 200);
    expect(await edit('rep1', version: 2, status: 'new'), 403);
    // an old version is still a conflict
    expect(await edit('rep1', version: 1, status: 'new'), 409);
    expect(await edit('manager', version: 2, status: 'new'), 200);
  });

  test("a rep cannot edit another rep's lead", () async {
    final (int status, _Json _) = await send(
      'PATCH',
      '/leads/$_rep2Lead',
      body: <String, Object?>{'version': 1, 'name': 'Mine now'},
      token: await signIn('rep1'),
    );
    expect(status, 403);
  });
}
