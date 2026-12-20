import 'mock_lead.dart';

const List<(String, String)> _customers = <(String, String)>[
  ('Ananya Rao', 'Rao Provision Stores, Bengaluru'),
  ('Basavaraj Patil', 'Patil Traders, Hubballi'),
  ('Chaitra Gowda', 'Gowda Supermarket, Mysuru'),
  ('Deepak Shetty', 'Shetty Electricals, Mangaluru'),
  ('Eshwar Naik', 'Naik General Store, Karwar'),
  ('Farhan Khan', 'Khan Textiles, Kalaburagi'),
  ('Geetha Hegde', 'Hegde Organics, Sirsi'),
  ('Harish Kulkarni', 'Kulkarni Books, Dharwad'),
  ('Indira Murthy', 'Murthy Silks, Mysuru'),
  ('Jagadish Kamath', 'Kamath Foods, Udupi'),
  ('Kavya Bhat', 'Bhat Bakery, Puttur'),
  ('Lokesh Reddy', 'Reddy Hardware, Ballari'),
  ('Meera Desai', 'Desai Pharmacy, Belagavi'),
  ('Naveen Kumar', 'Kumar Mobiles, Tumakuru'),
  ('Pallavi Joshi', 'Joshi Stationers, Vijayapura'),
  ('Qureshi Imran', 'Imran Footwear, Bidar'),
  ('Raghavendra Acharya', 'Acharya Jewellers, Udupi'),
  ('Savitha Nayak', 'Nayak Home Needs, Shivamogga'),
  ('Tejas Gowda', 'Tejas Agro, Mandya'),
  ('Umesh Poojary', 'Poojary Marine, Malpe'),
  ('Vidya Shenoy', 'Shenoy Spices, Mangaluru'),
  ('Wasim Akhtar', 'Akhtar Furniture, Raichur'),
  ('Yashaswini Urs', 'Urs Handicrafts, Channapatna'),
  ('Zoya Fernandes', 'Fernandes Cafe, Madikeri'),
  ('Arjun Biradar', 'Biradar Cement, Bagalkote'),
  ('Bhavana Iyengar', 'Iyengar Bakery, Hassan'),
  ('Chandan Hiremath', 'Hiremath Motors, Gadag'),
  ('Divya Prabhu', 'Prabhu Stores, Kundapura'),
  ('Girish Angadi', 'Angadi Kirana, Haveri'),
  ('Hema Malini', 'Malini Boutique, Davanagere'),
];

const List<String> _statuses = <String>[
  'new',
  'contacted',
  'qualified',
  'new',
  'contacted',
  'won',
  'qualified',
  'lost',
];

List<MockLead> seedLeads() {
  final DateTime newest = DateTime.now().toUtc();
  return <MockLead>[
    for (final (int index, (String name, String company)) in _customers.indexed)
      MockLead(
        id:
            '00000000-0000-4000-8000-'
            '${(index + 1).toString().padLeft(12, '0')}',
        name: name,
        company: company,
        phone: '+9190000000${(index + 1).toString().padLeft(2, '0')}',
        status: _statuses[(index ~/ 2) % _statuses.length],
        assignedTo: index.isEven ? 'rep1' : 'rep2',
        version: 1,
        updatedAt: newest.subtract(Duration(hours: index + 1)),
      ),
  ];
}
