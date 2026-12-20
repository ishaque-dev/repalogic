import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';

import '../entities/lead_entity.dart';
import '../entities/lead_request_entity.dart';
import '../repositories/i_leads_repository.dart';

class SaveLeadUseCase implements UseCase<LeadEntity, LeadRequestEntity> {
  final ILeadsRepository _repository;

  SaveLeadUseCase({required this._repository});

  @override
  Future<Either<Failure, LeadEntity>> call({
    required LeadRequestEntity parameters,
  }) => _repository.saveLead(request: parameters);
}
