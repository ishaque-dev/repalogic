import 'mock_lead.dart';
import 'seed_leads.dart';

class LeadStore {
  LeadStore() {
    for (final MockLead lead in seedLeads()) {
      save(lead);
    }
  }

  final Map<String, MockLead> _leads = <String, MockLead>{};

  MockLead? find(String id) => _leads[id];

  void save(MockLead lead) => _leads[lead.id] = lead;

  List<MockLead> search({required String query, String? assignedTo}) {
    final String needle = query.trim().toLowerCase();
    return _leads.values
        .where(
          (MockLead lead) =>
              (assignedTo == null || lead.assignedTo == assignedTo) &&
              lead.name.toLowerCase().contains(needle),
        )
        .toList()
      ..sort((MockLead a, MockLead b) {
        final int byDate = b.updatedAt.compareTo(a.updatedAt);
        return byDate != 0 ? byDate : a.id.compareTo(b.id);
      });
  }
}
