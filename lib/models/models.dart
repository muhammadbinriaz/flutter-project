enum LeadStatus { newLead, contacted, qualified, notFit }

class CompanyProfile {
  const CompanyProfile({
    required this.companyName,
    required this.domain,
    required this.ticker,
    required this.cik,
    required this.industry,
    required this.headquarters,
    required this.chiefExecutive,
    required this.employeeCount,
    required this.annualRevenue,
    required this.revenueCurrency,
    required this.revenueFiscalYear,
    required this.foundedYear,
    required this.companySummary,
    required this.sourceUrls,
    required this.dataSource,
    required this.dataAsOf,
    required this.dataNote,
  });

  factory CompanyProfile.fromJson(Map<String, dynamic> json) {
    final rawSources =
        json['source_urls'] ??
        json['company_sources'] ??
        const <String, dynamic>{};
    final sources = rawSources is Map
        ? Map<String, String>.fromEntries(
            rawSources.entries
                .where(
                  (entry) =>
                      entry.key is String &&
                      entry.value is String &&
                      (entry.value as String).isNotEmpty,
                )
                .map(
                  (entry) =>
                      MapEntry(entry.key as String, entry.value as String),
                ),
          )
        : <String, String>{};

    return CompanyProfile(
      companyName: json['company_name'] as String,
      domain: json['domain'] as String,
      ticker: json['ticker'] as String? ?? '',
      cik: json['cik'] as String? ?? '',
      industry: json['industry'] as String? ?? '',
      headquarters: json['headquarters'] as String? ?? '',
      chiefExecutive: json['chief_executive'] as String? ?? '',
      employeeCount: (json['employee_count'] as num?)?.toInt(),
      annualRevenue: (json['annual_revenue'] as num?)?.toDouble(),
      revenueCurrency: json['revenue_currency'] as String? ?? 'USD',
      revenueFiscalYear: (json['revenue_fiscal_year'] as num?)?.toInt(),
      foundedYear: (json['founded_year'] as num?)?.toInt(),
      companySummary: json['company_summary'] as String? ?? '',
      sourceUrls: sources,
      dataSource:
          json['company_data_source'] as String? ??
          (json.containsKey('ticker') ? 'catalog' : 'unverified_ai'),
      dataAsOf:
          json['company_data_as_of'] as String? ??
          json['data_as_of'] as String?,
      dataNote: json['company_data_note'] as String? ?? '',
    );
  }

  final String companyName;
  final String domain;
  final String ticker;
  final String cik;
  final String industry;
  final String headquarters;
  final String chiefExecutive;
  final int? employeeCount;
  final double? annualRevenue;
  final String revenueCurrency;
  final int? revenueFiscalYear;
  final int? foundedYear;
  final String companySummary;
  final Map<String, String> sourceUrls;
  final String dataSource;
  final String? dataAsOf;
  final String dataNote;
}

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
    required this.ticker,
    required this.cik,
    required this.headquarters,
    required this.chiefExecutive,
    required this.employeeCount,
    required this.annualRevenue,
    required this.revenueCurrency,
    required this.revenueFiscalYear,
    required this.foundedYear,
    required this.companySummary,
    required this.companyDataSource,
    required this.companyDataAsOf,
    required this.companySources,
    required this.companyDataNote,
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
      ticker: json['company_ticker'] as String? ?? '',
      cik: json['company_cik'] as String? ?? '',
      headquarters: json['headquarters'] as String? ?? '',
      chiefExecutive: json['chief_executive'] as String? ?? '',
      employeeCount: (json['employee_count'] as num?)?.toInt(),
      annualRevenue: (json['annual_revenue'] as num?)?.toDouble(),
      revenueCurrency: json['revenue_currency'] as String? ?? 'USD',
      revenueFiscalYear: (json['revenue_fiscal_year'] as num?)?.toInt(),
      foundedYear: (json['founded_year'] as num?)?.toInt(),
      companySummary: json['company_summary'] as String? ?? '',
      companyDataSource: json['company_data_source'] as String? ?? 'manual',
      companyDataAsOf: json['company_data_as_of'] as String?,
      companySources: _stringMap(json['company_sources']),
      companyDataNote: json['company_data_note'] as String? ?? '',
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
  final String ticker;
  final String cik;
  final String headquarters;
  final String chiefExecutive;
  final int? employeeCount;
  final double? annualRevenue;
  final String revenueCurrency;
  final int? revenueFiscalYear;
  final int? foundedYear;
  final String companySummary;
  final String companyDataSource;
  final String? companyDataAsOf;
  final Map<String, String> companySources;
  final String companyDataNote;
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

Map<String, String> _stringMap(dynamic value) {
  if (value is! Map) return {};
  return Map<String, String>.fromEntries(
    value.entries
        .where(
          (entry) =>
              entry.key is String &&
              entry.value is String &&
              (entry.value as String).isNotEmpty,
        )
        .map((entry) => MapEntry(entry.key as String, entry.value as String)),
  );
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
