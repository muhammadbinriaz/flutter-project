enum LeadStatus { newLead, contacted, qualified }

class Lead {
  const Lead({
    required this.name,
    required this.company,
    required this.status,
    required this.score,
    required this.email,
    required this.title,
    required this.industry,
    required this.website,
    required this.tags,
    required this.coldEmail,
  });

  final String name;
  final String company;
  final LeadStatus status;
  final int score;
  final String email;
  final String title;
  final String industry;
  final String website;
  final List<String> tags;
  final String coldEmail;

  String get initials {
    final words = name.split(' ');
    return words.length == 1
        ? words.first.substring(0, 1)
        : '${words.first[0]}${words.last[0]}';
  }
}

String statusText(LeadStatus status) => switch (status) {
      LeadStatus.newLead => 'New',
      LeadStatus.contacted => 'Contacted',
      LeadStatus.qualified => 'Qualified',
    };