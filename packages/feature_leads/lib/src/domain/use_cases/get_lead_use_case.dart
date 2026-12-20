import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';

import '../entities/lead_entity.dart';
import '../repositories/i_leads_repository.dart';

class GetLeadUseCase implements UseCase<LeadEntity, String> {
  final ILeadsRepository _repository;

  GetLeadUseCase({required this._repository});

  @override
  Future<Either<Failure, LeadEntity>> call({required String parameters}) =>
      _repository.getLead(id: parameters);
}
