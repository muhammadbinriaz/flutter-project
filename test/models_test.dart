import 'package:flutter_test/flutter_test.dart';
import 'package:leads_generation_mvp/models/models.dart';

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
