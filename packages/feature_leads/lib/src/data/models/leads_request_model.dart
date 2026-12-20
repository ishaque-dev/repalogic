import '../../domain/entities/leads_request_entity.dart';

class LeadsRequestModel {
  final int page;
  final String search;

  const LeadsRequestModel({required this.page, required this.search});

  factory LeadsRequestModel.fromEntity(LeadsRequestEntity entity) =>
      LeadsRequestModel(page: entity.page, search: entity.search.trim());

  Map<String, Object?> toQueryParameters() => <String, Object?>{
    'page': page,
    'q': search,
  };
}
