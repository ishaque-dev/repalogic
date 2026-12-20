import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';

import '../entities/lead_entity.dart';
import '../entities/lead_request_entity.dart';
import '../entities/leads_request_entity.dart';
import '../entities/leads_response_entity.dart';

abstract interface class ILeadsRepository {
  Future<Either<Failure, LeadsResponseEntity>> getSavedLeads({
    required LeadsRequestEntity request,
  });

  Future<Either<Failure, LeadsResponseEntity>> fetchLeads({
    required LeadsRequestEntity request,
  });

  Future<Either<Failure, LeadEntity>> getLead({required String id});

  Future<Either<Failure, LeadEntity>> saveLead({
    required LeadRequestEntity request,
  });

  Stream<Either<Failure, Unit>> watchLeadChanges();
}
