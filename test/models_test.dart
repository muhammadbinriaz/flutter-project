import 'package:flutter_test/flutter_test.dart';
import 'package:leads_generation_mvp/models/models.dart';
import 'package:leads_generation_mvp/repository/lead_repository.dart';

Map<String, dynamic> leadJson({String status = 'new', int? score}) => {
  'id': 'lead-id',
  'campaign_id': 'campaign-id',
  'company_name': 'Example Company',
  'contact_name': '',
  'email': '',
  'title': '',
  'industry': '',
  'website': '',
  'source_url': 'https://example.com/about',
  'status': status,
  'fit_score': score,
  'score_rationale': '',
  'ai_summary': '',
  'outreach_draft': '',
};

void main() {
  test('parses catalog company provenance and public-company fields', () {
    final profile = CompanyProfile.fromJson({
      'company_name': 'Amazon.com, Inc.',
      'domain': 'amazon.com',
      'ticker': 'AMZN',
      'cik': '0001018724',
      'industry': 'Online retail and cloud computing',
      'headquarters': 'Seattle, Washington',
      'chief_executive': 'Andy Jassy',
      'employee_count': 1556000,
      'annual_revenue': 637959000000,
      'revenue_currency': 'USD',
      'revenue_fiscal_year': 2024,
      'founded_year': 1994,
      'company_summary': 'Consumer and cloud services.',
      'source_urls': {'financials': 'https://www.sec.gov/'},
      'data_as_of': '2025-02-07',
    });

    expect(profile.dataSource, 'catalog');
    expect(profile.ticker, 'AMZN');
    expect(profile.employeeCount, 1556000);
    expect(profile.revenueFiscalYear, 2024);
    expect(profile.sourceUrls['financials'], 'https://www.sec.gov/');
  });

  test('keeps unknown-domain profiles labeled unverified without sources', () {
    final profile = CompanyProfile.fromJson({
      'company_name': 'Example Inc.',
      'domain': 'example.com',
      'company_data_source': 'unverified_ai',
      'company_data_note': 'Not live web research.',
    });

    expect(profile.dataSource, 'unverified_ai');
    expect(profile.sourceUrls, isEmpty);
    expect(profile.dataNote, 'Not live web research.');
  });

  test('normalizes company URLs to host names only', () {
    expect(
      LeadRepository.normalizeCompanyDomain(
        'https://www.Amazon.com/about?ref=example',
      ),
      'amazon.com',
    );
    expect(LeadRepository.normalizeCompanyDomain('amazon'), isNull);
    expect(LeadRepository.normalizeCompanyDomain('ftp://amazon.com'), isNull);
  });

  test('maps persisted status values and preserves an unscored lead', () {
    final lead = Lead.fromJson(leadJson());

    expect(lead.status, LeadStatus.newLead);
    expect(lead.score, isNull);
    expect(lead.company, 'Example Company');
    expect(lead.sourceUrl, 'https://example.com/about');
  });

  test('rejects unknown persisted statuses', () {
    expect(
      () => Lead.fromJson(leadJson(status: 'pending')),
      throwsFormatException,
    );
  });

  test('maps completed AI analysis to a scored lead', () {
    final lead = Lead.fromJson(leadJson(status: 'qualified', score: 82));

    expect(lead.status, LeadStatus.qualified);
    expect(lead.score, 82);
    expect(statusDatabaseValue(LeadStatus.notFit), 'not_fit');
  });
}
