import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';

import '../entities/leads_request_entity.dart';
import '../entities/leads_response_entity.dart';
import '../repositories/i_leads_repository.dart';

class GetSavedLeadsUseCase
    implements UseCase<LeadsResponseEntity, LeadsRequestEntity> {
  final ILeadsRepository _repository;

  GetSavedLeadsUseCase({required this._repository});

  @override
  Future<Either<Failure, LeadsResponseEntity>> call({
    required LeadsRequestEntity parameters,
  }) => _repository.getSavedLeads(request: parameters);
}
