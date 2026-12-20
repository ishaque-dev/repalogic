import 'package:core_network/core_network.dart';
import 'package:dio/dio.dart';

import '../data_sources/i_leads_remote_ds.dart';
import '../models/lead_conflict_failure.dart';
import '../models/lead_model.dart';
import '../models/leads_request_model.dart';
import '../models/leads_response_model.dart';

class LeadsRemoteDsImpl implements ILeadsRemoteDs {
  final DioService _dioService;

  LeadsRemoteDsImpl({required this._dioService});

  @override
  Future<LeadsResponseModel> getLeads({
    required LeadsRequestModel request,
  }) async {
    try {
      final Response<Map<String, Object?>> response = await _dioService
          .makeRESTrequest<Map<String, Object?>>(
            urlPath: UrlStrings.leads,
            method: RequestMethod.getRequest,
            queryParameters: request.toQueryParameters(),
          );
      return LeadsResponseModel.fromJson(response.data);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorHandler.handle(error), stackTrace);
    }
  }

  @override
  Future<LeadModel> createLead({required LeadModel lead}) async {
    try {
      final Response<Map<String, Object?>> response = await _dioService
          .makeRESTrequest<Map<String, Object?>>(
            urlPath: UrlStrings.leads,
            method: RequestMethod.postRequest,
            data: lead.toCreateJson(),
          );
      return LeadModel.fromJson(response.data);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorHandler.handle(error), stackTrace);
    }
  }

  @override
  Future<LeadModel> updateLead({
    required LeadModel lead,
    required int version,
  }) async {
    try {
      final Response<Map<String, Object?>> response = await _dioService
          .makeRESTrequest<Map<String, Object?>>(
            urlPath: UrlStrings.lead(lead.id),
            method: RequestMethod.patchRequest,
            data: lead.toUpdateJson(version: version),
          );
      return LeadModel.fromJson(response.data);
    } on DioException catch (error, stackTrace) {
      final Object? body = error.response?.data;
      if (error.response?.statusCode == 409 &&
          body is Map<Object?, Object?> &&
          body['lead'] != null) {
        throw LeadConflictFailure(
          serverLead: LeadModel.fromJson(body['lead']),
          cause: error,
        );
      }
      Error.throwWithStackTrace(AppErrorHandler.handle(error), stackTrace);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorHandler.handle(error), stackTrace);
    }
  }
}
