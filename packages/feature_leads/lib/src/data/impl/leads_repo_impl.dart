import 'package:core/core.dart';
import 'package:core_network/core_network.dart';
import 'package:fpdart/fpdart.dart';

import '../../domain/entities/lead_entity.dart';
import '../../domain/entities/lead_request_entity.dart';
import '../../domain/entities/lead_status.dart';
import '../../domain/entities/leads_request_entity.dart';
import '../../domain/entities/leads_response_entity.dart';
import '../../domain/repositories/i_leads_repository.dart';
import '../data_sources/i_leads_local_ds.dart';
import '../data_sources/i_leads_remote_ds.dart';
import '../models/lead_model.dart';
import '../models/leads_request_model.dart';
import '../models/leads_response_model.dart';

class LeadsRepoImpl implements ILeadsRepository {
  final ILeadsRemoteDs _remoteDs;
  final ILeadsLocalDs _localDs;
  final INetworkInfo _networkInfo;
  final ISessionUserProvider _sessionUserProvider;

  LeadsRepoImpl({
    required this._remoteDs,
    required this._localDs,
    required this._networkInfo,
    required this._sessionUserProvider,
  });

  static const int _pageSize = 20;

  @override
  Future<Either<Failure, LeadsResponseEntity>> getSavedLeads({
    required LeadsRequestEntity request,
  }) => _guard(() async {
    final SessionUserEntity user = await _sessionUserProvider.requireUser();
    return _readSavedLeads(user, request);
  });

  @override
  Future<Either<Failure, LeadsResponseEntity>> fetchLeads({
    required LeadsRequestEntity request,
  }) => _guard(() async {
    // avoids waiting for retries when offline
    if (!await _networkInfo.isOnline) throw NetworkFailure();

    final SessionUserEntity user = await _sessionUserProvider.requireUser();
    final Map<String, int> knownVersions = await _localDs.getVersions(
      userId: user.userId,
    );
    final LeadsResponseModel response = await _remoteDs.getLeads(
      request: LeadsRequestModel.fromEntity(request),
    );
    // user may have logged out meanwhile
    await _sessionUserProvider.requireUser();
    await _localDs.cacheLeads(
      userId: user.userId,
      leads: response.leads,
      knownVersions: knownVersions,
    );

    final LeadsResponseEntity saved = await _readSavedLeads(user, request);
    return LeadsResponseEntity(
      leads: saved.leads,
      hasNextPage:
          saved.hasNextPage || response.total > request.page * _pageSize,
    );
  });

  @override
  Future<Either<Failure, LeadEntity>> getLead({required String id}) =>
      _guard(() async {
        final SessionUserEntity user = await _sessionUserProvider.requireUser();
        final LeadModel? lead = await _localDs.getLead(
          userId: user.userId,
          id: id,
        );
        if (lead == null) throw NotFoundFailure();
        return lead.toEntity();
      });

  @override
  Future<Either<Failure, LeadEntity>> saveLead({
    required LeadRequestEntity request,
  }) => _guard(() async {
    final SessionUserEntity user = await _sessionUserProvider.requireUser();
    final String? id = request.id;
    final LeadModel? current = id == null
        ? null
        : await _localDs.getLead(userId: user.userId, id: id);
    if (id != null && current == null) throw NotFoundFailure();
    _checkAllowed(user, request, current);

    final LeadModel lead = LeadModel(
      id: id ?? ApiFormat.newUuid(),
      name: request.name.trim(),
      company: request.company.trim(),
      phone: ApiFormat.indianMobile(request.phone),
      status: request.status,
      assignedTo: current?.assignedTo ?? user.userId,
      version: current?.version ?? 0,
      updatedAt: DateTime.now().toUtc(),
      isPending: true,
    );
    await _localDs.saveChange(
      userId: user.userId,
      lead: lead,
      isNew: current == null,
    );
    return lead.toEntity();
  });

  @override
  Stream<Either<Failure, Unit>> watchLeadChanges() =>
      _localDs.changes.map((_) => right(unit));

  void _checkAllowed(
    SessionUserEntity user,
    LeadRequestEntity request,
    LeadModel? current,
  ) {
    final bool isOwn = current == null || current.assignedTo == user.userId;
    if (!isOwn && !user.role.canEditTeamLeads) throw ForbiddenFailure();

    final List<LeadStatus> allowed = LeadStatus.allowedFor(
      user.role,
      current: current?.status,
    );
    if (!allowed.contains(request.status)) {
      throw ForbiddenFailure(message: AppErrorMessages.closeLeadForbidden);
    }
  }

  Future<LeadsResponseEntity> _readSavedLeads(
    SessionUserEntity user,
    LeadsRequestEntity request,
  ) async {
    final int wanted = request.page * _pageSize;
    // one extra to know if there is a next page
    final List<LeadModel> leads = await _localDs.getLeads(
      userId: user.userId,
      search: request.search,
      limit: wanted + 1,
    );
    return LeadsResponseEntity(
      leads: leads
          .take(wanted)
          .map((LeadModel lead) => lead.toEntity())
          .toList(growable: false),
      hasNextPage: leads.length > wanted,
    );
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return right(await action());
    } catch (error) {
      return left(AppErrorHandler.handle(error));
    }
  }
}
