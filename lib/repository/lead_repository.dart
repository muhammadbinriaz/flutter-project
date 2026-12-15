import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/models.dart';

class LeadRepository {
  LeadRepository(this._client);

  final SupabaseClient _client;

  Future<Campaign> loadOrCreateCampaign() async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Sign in before loading campaigns.');

    final existing = await _client
        .from('campaigns')
        .select()
        .eq('owner_id', user.id)
        .eq('is_active', true)
        .maybeSingle();
    if (existing != null) return Campaign.fromJson(existing);

    final created = await _client
        .from('campaigns')
        .insert({'owner_id': user.id})
        .select()
        .single();
    return Campaign.fromJson(created);
  }

  Future<Campaign> saveCampaign(Campaign campaign) async {
    final updated = await _client
        .from('campaigns')
        .update(campaign.toUpdateJson())
        .eq('id', campaign.id)
        .select()
        .single();
    return Campaign.fromJson(updated);
  }

  Future<List<Lead>> loadLeads(String campaignId) async {
    final rows = await _client
        .from('leads')
        .select()
        .eq('campaign_id', campaignId)
        .order('created_at', ascending: false);
    return rows.map(Lead.fromJson).toList();
  }

  Future<CompanyProfile> researchCompany(String website) async {
    final domain = normalizeCompanyDomain(website);
    if (domain == null) {
      throw const FormatException('Enter a valid company website.');
    }

    var catalogRecord = await _client
        .from('company_catalog')
        .select()
        .eq('domain', domain)
        .maybeSingle();
    catalogRecord ??= await _client.from('company_catalog').select().contains(
      'alternate_domains',
      [domain],
    ).maybeSingle();
    if (catalogRecord != null) {
      return CompanyProfile.fromJson(catalogRecord);
    }

    final response = await _client.functions.invoke(
      'research-company',
      body: {'website': domain},
    );
    if (response.data is! Map) {
      throw const FormatException(
        'Company research returned an invalid response.',
      );
    }
    return CompanyProfile.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<String> addCompanyProfile({
    required String campaignId,
    required CompanyProfile profile,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Sign in before adding a lead.');

    final lead = await _client
        .from('leads')
        .insert({
          'owner_id': user.id,
          'campaign_id': campaignId,
          'company_name': profile.companyName,
          'contact_name': profile.chiefExecutive,
          'title': profile.chiefExecutive.isEmpty
              ? ''
              : 'Chief Executive Officer',
          'industry': profile.industry,
          'website': 'https://${profile.domain}',
          'source_url':
              profile.sourceUrls['company'] ?? 'https://${profile.domain}',
          'company_ticker': profile.ticker,
          'company_cik': profile.cik,
          'headquarters': profile.headquarters,
          'chief_executive': profile.chiefExecutive,
          'employee_count': profile.employeeCount,
          'annual_revenue': profile.annualRevenue,
          'revenue_currency': profile.revenueCurrency,
          'revenue_fiscal_year': profile.revenueFiscalYear,
          'founded_year': profile.foundedYear,
          'company_summary': profile.companySummary,
          'company_data_source': profile.dataSource,
          'company_data_as_of': profile.dataAsOf,
          'company_sources': profile.sourceUrls,
          'company_data_note': profile.dataNote,
        })
        .select('id')
        .single();
    return lead['id'] as String;
  }

  Future<void> addLead({
    required String campaignId,
    required String company,
    required String name,
    required String email,
    required String title,
    required String industry,
    required String website,
    required String sourceUrl,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Sign in before adding a lead.');

    await _client.from('leads').insert({
      'owner_id': user.id,
      'campaign_id': campaignId,
      'company_name': company,
      'contact_name': name,
      'email': email,
      'title': title,
      'industry': industry,
      'website': website,
      'source_url': sourceUrl,
    });
  }

  Future<void> updateStatus(Lead lead, LeadStatus status) async {
    await _client
        .from('leads')
        .update({'status': statusDatabaseValue(status)})
        .eq('id', lead.id);
  }

  Future<void> analyzeLead(String leadId) async {
    await _client.functions.invoke('analyze-lead', body: {'lead_id': leadId});
  }

  static String? normalizeCompanyDomain(String input) {
    final value = input.trim();
    if (value.isEmpty) return null;
    final uri = Uri.tryParse(value.contains('://') ? value : 'https://$value');
    if (uri == null ||
        !uri.hasAuthority ||
        !['http', 'https'].contains(uri.scheme)) {
      return null;
    }
    final host = uri.host.toLowerCase();
    if (host.isEmpty || !host.contains('.')) return null;
    return host.startsWith('www.') ? host.substring(4) : host;
  }
}
