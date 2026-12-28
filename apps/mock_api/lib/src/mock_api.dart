import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'json_response.dart';
import 'lead_store.dart';
import 'mock_lead.dart';
import 'mock_users.dart';
import 'token_service.dart';

typedef _Body = Map<String, Object?>;

class MockApi {
  MockApi({required this._tokens, required this._leads});

  final TokenService _tokens;
  final LeadStore _leads;

  static const int pageSize = 20;

  Handler get handler {
    final Router router = Router()
      ..post('/auth/token', _login)
      ..post('/auth/refresh', _refresh)
      ..get('/leads', _listLeads)
      ..post('/leads', _createLead)
      ..patch('/leads/<id>', _editLead);
    return router.call;
  }

  Future<Response> _login(Request request) async {
    final _Body body = await _readBody(request);
    for (final MockUser user in mockUsers) {
      if (user.email == body['email'] && mockPassword == body['password']) {
        return jsonResponse(200, _tokens.issue(user));
      }
    }
    return errorResponse(
      401,
      'INVALID_CREDENTIALS',
      'Incorrect email or password.',
    );
  }

  Future<Response> _refresh(Request request) async {
    final Object? token = (await _readBody(request))['refreshToken'];
    final MockUser? user = token is String
        ? _tokens.userForRefreshToken(token)
        : null;
    if (user == null) return _unauthorized();
    return jsonResponse(200, _tokens.issue(user));
  }

  Response _listLeads(Request request) {
    final MockUser? user = _signedInUser(request);
    if (user == null) return _unauthorized();

    final Map<String, String> query = request.url.queryParameters;
    final int page = int.tryParse(query['page'] ?? '1') ?? 0;
    if (page < 1) return _invalid('page must be 1 or more.');

    final List<MockLead> matches = _leads.search(
      query: query['q'] ?? '',
      assignedTo: user.isManager ? null : user.id,
    );
    return jsonResponse(200, <String, Object?>{
      'data': <Map<String, Object?>>[
        for (final MockLead lead
            in matches.skip((page - 1) * pageSize).take(pageSize))
          lead.toJson(),
      ],
      'pagination': <String, Object?>{
        'page': page,
        'pageSize': pageSize,
        'total': matches.length,
      },
    });
  }

  Future<Response> _createLead(Request request) async {
    final MockUser? user = _signedInUser(request);
    if (user == null) return _unauthorized();

    final _Body body = await _readBody(request);
    if (body
        case {
          'id': final String id,
          'name': final String name,
          'company': final String company,
          'phone': final String phone,
          'status': final String status,
        }
        when MockLead.statuses.contains(status)) {
      final MockLead? existing = _leads.find(id);
      if (existing != null) {
        return _canAccess(user, existing)
            ? jsonResponse(200, existing.toJson())
            : _forbidden();
      }
      if (!_canSetStatus(user, status)) return _forbidden();

      final MockLead lead = MockLead(
        id: id,
        name: name,
        company: company,
        phone: phone,
        status: status,
        assignedTo: user.id,
        version: 1,
        updatedAt: DateTime.now().toUtc(),
      );
      _leads.save(lead);
      return jsonResponse(201, lead.toJson());
    }
    return _invalid('id, name, company, phone and a valid status are needed.');
  }

  Future<Response> _editLead(Request request, String id) async {
    final MockUser? user = _signedInUser(request);
    if (user == null) return _unauthorized();

    final MockLead? lead = _leads.find(id);
    if (lead == null) {
      return errorResponse(404, 'NOT_FOUND', 'This lead does not exist.');
    }
    if (!_canAccess(user, lead)) return _forbidden();

    final _Body body = await _readBody(request);
    final Object? version = body['version'];
    final Object? name = body['name'];
    final Object? company = body['company'];
    final Object? phone = body['phone'];
    final Object? status = body['status'];
    if (version is! int ||
        name is! String? ||
        company is! String? ||
        phone is! String? ||
        status is! String? ||
        (status != null && !MockLead.statuses.contains(status))) {
      return _invalid('version and valid lead fields are needed.');
    }

    final bool changesStatus = status != null && status != lead.status;
    if (changesStatus && !_canSetStatus(user, status)) return _forbidden();

    if (version != lead.version) {
      return errorResponse(
        409,
        'VERSION_CONFLICT',
        'This lead was changed by someone else.',
        extra: <String, Object?>{'lead': lead.toJson()},
      );
    }

    // after the version check, so a conflict stays a 409
    if (changesStatus && !_canSetStatus(user, lead.status)) return _forbidden();

    final MockLead edited = lead.edited(
      name: name,
      company: company,
      phone: phone,
      status: status,
    );
    _leads.save(edited);
    return jsonResponse(200, edited.toJson());
  }

  bool _canAccess(MockUser user, MockLead lead) =>
      user.isManager || lead.assignedTo == user.id;

  bool _canSetStatus(MockUser user, String status) =>
      user.isManager || !MockLead.closedStatuses.contains(status);

  MockUser? _signedInUser(Request request) {
    final String header = request.headers['authorization'] ?? '';
    const String prefix = 'Bearer ';
    if (!header.startsWith(prefix)) return null;
    return _tokens.userForAccessToken(header.substring(prefix.length));
  }

  Future<_Body> _readBody(Request request) async {
    try {
      final Object? body = jsonDecode(await request.readAsString());
      return body is _Body ? body : const <String, Object?>{};
    } on FormatException {
      return const <String, Object?>{};
    }
  }

  Response _unauthorized() => errorResponse(
    401,
    'UNAUTHORIZED',
    'Your session has expired. Please sign in again.',
  );

  Response _forbidden() => errorResponse(
    403,
    'FORBIDDEN',
    'You do not have permission to perform this action.',
  );

  Response _invalid(String detail) =>
      errorResponse(422, 'VALIDATION_ERROR', detail);
}
