import '../models/lead_model.dart';
import '../models/leads_request_model.dart';
import '../models/leads_response_model.dart';

abstract interface class ILeadsRemoteDs {
  Future<LeadsResponseModel> getLeads({required LeadsRequestModel request});

  Future<LeadModel> createLead({required LeadModel lead});

  Future<LeadModel> updateLead({required LeadModel lead, required int version});
}
