enum LeadStatus { newLead, contacted, qualified, notFit }

class Lead {
  const Lead({
    required this.id,
    required this.campaignId,
    required this.name,
    required this.company,
    required this.status,
    required this.score,
    required this.email,
    required this.title,
    required this.industry,
    required this.website,
    required this.sourceUrl,
    required this.scoreRationale,
    required this.aiSummary,
    required this.coldEmail,
  });

  factory Lead.fromJson(Map<String, dynamic> json) {
    final statusValue = json['status'] as String;
    final status = switch (statusValue) {
      'new' => LeadStatus.newLead,
      'contacted' => LeadStatus.contacted,
      'qualified' => LeadStatus.qualified,
      'not_fit' => LeadStatus.notFit,
      _ => throw FormatException('Unknown lead status: $statusValue'),
    };

    return Lead(
      id: json['id'] as String,
      campaignId: json['campaign_id'] as String,
      name: json['contact_name'] as String? ?? '',
      company: json['company_name'] as String,
      status: status,
      score: json['fit_score'] as int?,
      email: json['email'] as String? ?? '',
      title: json['title'] as String? ?? '',
      industry: json['industry'] as String? ?? '',
      website: json['website'] as String? ?? '',
      sourceUrl: json['source_url'] as String? ?? '',
      scoreRationale: json['score_rationale'] as String? ?? '',
      aiSummary: json['ai_summary'] as String? ?? '',
      coldEmail: json['outreach_draft'] as String? ?? '',
    );
  }

  final String id;
  final String campaignId;
  final String name;
  final String company;
  final LeadStatus status;
  final int? score;
  final String email;
  final String title;
  final String industry;
  final String website;
  final String sourceUrl;
  final String scoreRationale;
  final String aiSummary;
  final String coldEmail;

  String get initials {
    final words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty);
    if (words.isEmpty) return company.substring(0, 1).toUpperCase();
    final parts = words.toList();
    return parts.length == 1
        ? parts.first.substring(0, 1).toUpperCase()
        : '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class Campaign {
  const Campaign({
    required this.id,
    required this.name,
    required this.productDescription,
    required this.idealCustomerProfile,
  });

  factory Campaign.fromJson(Map<String, dynamic> json) => Campaign(
    id: json['id'] as String,
    name: json['name'] as String,
    productDescription: json['product_description'] as String,
    idealCustomerProfile: json['ideal_customer_profile'] as String,
  );

  final String id;
  final String name;
  final String productDescription;
  final String idealCustomerProfile;

  Map<String, dynamic> toUpdateJson() => {
    'name': name,
    'product_description': productDescription,
    'ideal_customer_profile': idealCustomerProfile,
  };
}

String statusText(LeadStatus status) => switch (status) {
  LeadStatus.newLead => 'New',
  LeadStatus.contacted => 'Contacted',
  LeadStatus.qualified => 'Qualified',
  LeadStatus.notFit => 'Not a fit',
};

String statusDatabaseValue(LeadStatus status) => switch (status) {
  LeadStatus.newLead => 'new',
  LeadStatus.contacted => 'contacted',
  LeadStatus.qualified => 'qualified',
  LeadStatus.notFit => 'not_fit',
};
