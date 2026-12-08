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
}
