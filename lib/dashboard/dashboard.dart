import 'dart:convert';
import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/models.dart';
import '../repository/lead_repository.dart';
import '../theme/theme.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({
    super.key,
    required this.displayName,
    required this.email,
    required this.onLogout,
  });

  final String displayName;
  final String email;
  final VoidCallback onLogout;

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final _search = TextEditingController();
  late final LeadRepository _repository;
  List<Lead> _leads = [];
  Campaign? _campaign;
  bool _isLoading = true;
  bool _isAnalyzing = false;
  String? _loadError;
  late String _displayName;
  int _tab = 0;
  LeadStatus? _filter;

  @override
  void initState() {
    super.initState();
    _displayName = widget.displayName;
    _repository = LeadRepository(Supabase.instance.client);
    _loadData();
  }

  List<Lead> get _visibleLeads {
    final query = _search.text.toLowerCase().trim();
    return _leads.where((lead) {
      final matchesFilter = _filter == null || lead.status == _filter;
      final matchesSearch =
          query.isEmpty ||
          lead.name.toLowerCase().contains(query) ||
          lead.company.toLowerCase().contains(query);
      return matchesFilter && matchesSearch;
    }).toList();
  }

  int get _qualified =>
      _leads.where((lead) => lead.status == LeadStatus.qualified).length;
  int get _newCount =>
      _leads.where((lead) => lead.status == LeadStatus.newLead).length;
  int get _contacted =>
      _leads.where((lead) => lead.status == LeadStatus.contacted).length;
  int get _averageScore {
    final scores = _leads.map((lead) => lead.score).whereType<int>().toList();
    if (scores.isEmpty) return 0;
    return (scores.reduce((total, score) => total + score) / scores.length)
        .round();
  }

  bool get _hasScores => _leads.any((lead) => lead.score != null);

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final campaign = await _repository.loadOrCreateCampaign();
      final leads = await _repository.loadLeads(campaign.id);
      if (!mounted) return;
      setState(() {
        _campaign = campaign;
        _leads = leads;
        _isLoading = false;
      });
    } on PostgrestException catch (error) {
      if (mounted) {
        setState(() {
          _loadError = error.message;
          _isLoading = false;
        });
      }
    } on AuthException catch (error) {
      if (mounted) {
        setState(() {
          _loadError = error.message;
          _isLoading = false;
        });
      }
    } on FormatException catch (error) {
      if (mounted) {
        setState(() {
          _loadError = error.message;
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              children: [
                _topBar(),
                Expanded(
                  child: IndexedStack(
                    index: _tab,
                    children: [_home(), _leadsPage(), _insights(), _profile()],
                  ),
                ),
                _bottomBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 26),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          _avatar(_userInitials),
          const SizedBox(width: 12),
          const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Leads MVP',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              Text(
                'L E A D   F L O W',
                style: TextStyle(color: AppColors.muted, fontSize: 8),
              ),
            ],
          ),
          const Spacer(),
          IconButton.outlined(
            tooltip: 'Notifications',
            onPressed: () => _message('No new notifications'),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ],
      ),
    );
  }

  Widget _home() {
    final now = DateTime.now();
    const weekdays = [
      'MONDAY',
      'TUESDAY',
      'WEDNESDAY',
      'THURSDAY',
      'FRIDAY',
      'SATURDAY',
      'SUNDAY',
    ];
    const months = [
      'JANUARY',
      'FEBRUARY',
      'MARCH',
      'APRIL',
      'MAY',
      'JUNE',
      'JULY',
      'AUGUST',
      'SEPTEMBER',
      'OCTOBER',
      'NOVEMBER',
      'DECEMBER',
    ];
    final emailName = widget.email.split('@').first;
    final greeting = _displayName.isNotEmpty
        ? _displayName
        : emailName.isEmpty
        ? 'there'
        : '${emailName[0].toUpperCase()}${emailName.substring(1)}';
    return ListView(
      padding: const EdgeInsets.fromLTRB(25, 28, 25, 30),
      children: [
        Text(
          '${weekdays[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}',
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Welcome, $greeting',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        const Text("Here's what's happening with your leads."),
        const SizedBox(height: 26),
        if (_campaign != null &&
            (_campaign!.productDescription.isEmpty ||
                _campaign!.idealCustomerProfile.isEmpty))
          _campaignSetupCard(),
        if (_loadError != null) _errorCard(_loadError!),
        _pipelineCard(),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _metric(
                'New leads',
                '$_newCount',
                'Ready for outreach',
                Icons.group_add_outlined,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _metric(
                'Average score',
                _hasScores ? '$_averageScore/100' : '—',
                _hasScores ? 'AI fit score' : 'Analyze leads to score',
                Icons.bar_chart_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 26),
        _sectionTitle(
          'Priority leads',
          'See all',
          () => setState(() => _tab = 1),
        ),
        const SizedBox(height: 12),
        if (_isLoading)
          const Center(child: CircularProgressIndicator())
        else if (_leads.isEmpty)
          const Text('Add a sourced company to start your pipeline.')
        else
          ..._leads.take(3).map(_leadCard),
        const SizedBox(height: 12),
        _demoAction(),
      ],
    );
  }

  Widget _leadsPage() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(25, 28, 25, 30),
      children: [
        const Text(
          'YOUR LEADS',
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text('Lead sheet', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 18),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'Search leads or companies',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            _filterChip('All', null),
            _filterChip('New', LeadStatus.newLead),
            _filterChip('Contacted', LeadStatus.contacted),
            _filterChip('Qualified', LeadStatus.qualified),
            _filterChip('Not a fit', LeadStatus.notFit),
          ],
        ),
        const SizedBox(height: 16),
        if (_isLoading)
          const Center(child: CircularProgressIndicator())
        else if (_loadError != null)
          _errorCard(_loadError!)
        else if (_visibleLeads.isEmpty)
          Text(
            _leads.isEmpty
                ? 'No leads yet. Add a company and its source to get started.'
                : 'No leads match your search and status filter.',
            style: const TextStyle(color: AppColors.muted),
          )
        else
          ..._visibleLeads.map(_leadCard),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _openAddLead,
          icon: const Icon(Icons.add),
          label: const Text('Add sourced lead'),
        ),
      ],
    );
  }

  Widget _insights() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(25, 28, 25, 30),
      children: [
        Text('Insights', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text('A quick read on your lead pipeline.'),
        const SizedBox(height: 22),
        _infoCard('Lead status', [
          'New leads: $_newCount',
          'Contacted leads: $_contacted',
          'Qualified leads: $_qualified',
          'Not a fit: ${_leads.where((lead) => lead.status == LeadStatus.notFit).length}',
        ]),
        const SizedBox(height: 16),
        _infoCard('Pipeline snapshot', [
          'Total leads: ${_leads.length}',
          'Average lead score: ${_hasScores ? '$_averageScore/100' : 'Not analyzed'}',
          'Qualified share: ${_leads.isEmpty ? 0 : (_qualified * 100 / _leads.length).round()}%',
        ]),
      ],
    );
  }

  Widget _profile() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(25, 28, 25, 110),
      children: [
        Text('Your profile', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text('Workspace preferences and lead tools.'),
        const SizedBox(height: 22),
        _infoCard('Account', [
          if (_displayName.isNotEmpty) _displayName,
          widget.email,
        ]),
        const SizedBox(height: 16),
        _actionRow(
          Icons.edit_outlined,
          'Update display name',
          'Change how your name appears in the workspace',
          _updateDisplayName,
        ),
        _actionRow(
          Icons.tune_rounded,
          'Campaign settings',
          'Set your offer and ideal customer profile',
          _openCampaignSettings,
        ),
        _actionRow(
          Icons.person_add_alt_1_outlined,
          'Add a sourced lead',
          'Save verified business details and their source',
          _openAddLead,
        ),
        OutlinedButton.icon(
          onPressed: widget.onLogout,
          icon: const Icon(Icons.logout),
          label: const Text('Log out'),
        ),
        const SizedBox(height: 16),
        _actionRow(
          Icons.file_download_outlined,
          'Export lead sheet',
          'Download your campaign data as CSV',
          _export,
        ),
      ],
    );
  }

  Widget _pipelineCard() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Lead quality pipeline',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Text(
            _hasScores ? '$_averageScore/100' : '—',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 42,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _leads.isEmpty
                ? Container(height: 11, color: Colors.white24)
                : Row(
                    children: [
                      if (_newCount > 0)
                        Expanded(
                          flex: _newCount,
                          child: Container(height: 11, color: AppColors.sky),
                        ),
                      if (_contacted > 0)
                        Expanded(
                          flex: _contacted,
                          child: Container(height: 11, color: AppColors.amber),
                        ),
                      if (_qualified > 0)
                        Expanded(
                          flex: _qualified,
                          child: Container(height: 11, color: AppColors.purple),
                        ),
                      if (_leads.any(
                        (lead) => lead.status == LeadStatus.notFit,
                      ))
                        Expanded(
                          flex: _leads
                              .where((lead) => lead.status == LeadStatus.notFit)
                              .length,
                          child: Container(
                            height: 11,
                            color: const Color(0xFFFCA5A5),
                          ),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 12),
          Text(
            'New $_newCount  ·  Contacted $_contacted  ·  Qualified $_qualified  ·  Not a fit ${_leads.where((lead) => lead.status == LeadStatus.notFit).length}',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _metric(String title, String value, String subtitle, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
          ),
          Text(
            subtitle,
            style: const TextStyle(color: AppColors.muted, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _leadCard(Lead lead) {
    return GestureDetector(
      onTap: () => _showDetails(lead),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: _cardDecoration(),
        child: Row(
          children: [
            _avatar(lead.initials, small: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lead.name.isEmpty ? lead.company : lead.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    lead.company,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _statusPill(lead.status),
                ],
              ),
            ),
            Text(
              lead.score == null ? '—' : '${lead.score}',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusPill(LeadStatus status) {
    final color = status == LeadStatus.qualified
        ? AppColors.softBlue
        : status == LeadStatus.contacted
        ? const Color(0xFFFFF0E0)
        : status == LeadStatus.notFit
        ? const Color(0xFFFFE4E6)
        : const Color(0xFFEAF6FF);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        statusText(status),
        style: const TextStyle(fontSize: 10, color: AppColors.primary),
      ),
    );
  }

  Widget _filterChip(String label, LeadStatus? status) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter == status,
      onSelected: (_) => setState(() => _filter = status),
    );
  }

  Widget _sectionTitle(String title, String action, VoidCallback onTap) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        TextButton(onPressed: onTap, child: Text(action)),
      ],
    );
  }

  Widget _demoAction() {
    return FilledButton.icon(
      onPressed: _openAddLead,
      icon: const Icon(Icons.add),
      label: const Text('Add a sourced lead'),
    );
  }

  Widget _infoCard(String title, List<String> lines) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(line),
            ),
        ],
      ),
    );
  }

  Widget _campaignSetupCard() {
    return Card(
      color: AppColors.softBlue,
      child: ListTile(
        leading: const Icon(Icons.tune_rounded, color: AppColors.primary),
        title: const Text('Set up your campaign'),
        subtitle: const Text(
          'Add your offer and ideal customer profile before AI analysis.',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: _openCampaignSettings,
      ),
    );
  }

  Widget _errorCard(String error) {
    return Card(
      color: const Color(0xFFFFE4E6),
      child: ListTile(
        leading: const Icon(Icons.error_outline, color: Colors.red),
        title: const Text('Could not load your workspace'),
        subtitle: Text(error),
        trailing: IconButton(
          tooltip: 'Retry',
          onPressed: _loadData,
          icon: const Icon(Icons.refresh),
        ),
      ),
    );
  }

  Widget _actionRow(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Widget _bottomBar() {
    const labels = ['Home', 'Leads', 'Insights', 'Profile'];
    const icons = [
      Icons.home_outlined,
      Icons.person_search_outlined,
      Icons.bar_chart_rounded,
      Icons.person_outline_rounded,
    ];
    return Container(
      height: 78,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _tab = i),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icons[i],
                      color: _tab == i ? AppColors.primary : AppColors.muted,
                    ),
                    Text(
                      labels[i],
                      style: TextStyle(
                        color: _tab == i ? AppColors.primary : AppColors.muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _avatar(String text, {bool small = false}) {
    final size = small ? 46.0 : 44.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.softBlue,
        borderRadius: BorderRadius.circular(small ? 14 : 13),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  String get _userInitials {
    final source = _displayName.isEmpty
        ? widget.email.split('@').first
        : _displayName;
    final parts = source.trim().split(RegExp(r'\s+'));
    if (source.trim().isEmpty) return 'L';
    return parts.length == 1
        ? parts.first.substring(0, 1).toUpperCase()
        : '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.border),
    );
  }

  Future<void> _openAddLead() async {
    final controllers = {
      'company': TextEditingController(),
      'name': TextEditingController(),
      'email': TextEditingController(),
      'title': TextEditingController(),
      'industry': TextEditingController(),
      'website': TextEditingController(),
      'source': TextEditingController(),
    };
    final formKey = GlobalKey<FormState>();
    Map<String, String>? result;
    try {
      result = await showDialog<Map<String, String>>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Add sourced lead'),
          content: SizedBox(
            width: 440,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: controllers['company'],
                      autofocus: true,
                      decoration: const InputDecoration(
                        labelText: 'Company name *',
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Company name is required.'
                          : null,
                    ),
                    _leadInput(controllers['name']!, 'Contact name'),
                    _leadInput(controllers['title']!, 'Contact title'),
                    _leadInput(controllers['email']!, 'Business email'),
                    _leadInput(controllers['industry']!, 'Industry'),
                    _leadInput(controllers['website']!, 'Company website'),
                    TextFormField(
                      controller: controllers['source'],
                      decoration: const InputDecoration(
                        labelText: 'Source URL *',
                        hintText: 'https://...',
                      ),
                      validator: (value) {
                        final uri = Uri.tryParse(value?.trim() ?? '');
                        if (uri == null ||
                            !uri.hasAuthority ||
                            !['http', 'https'].contains(uri.scheme)) {
                          return 'Enter the public URL where you verified this lead.';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                Navigator.pop(
                  dialogContext,
                  controllers.map(
                    (key, value) => MapEntry(key, value.text.trim()),
                  ),
                );
              },
              child: const Text('Save lead'),
            ),
          ],
        ),
      );
    } finally {
      for (final controller in controllers.values) {
        controller.dispose();
      }
    }
    if (result == null) return;
    final campaign = _campaign;
    if (campaign == null) {
      _message('Your campaign is not ready yet. Retry loading the workspace.');
      return;
    }
    try {
      await _repository.addLead(
        campaignId: campaign.id,
        company: result['company']!,
        name: result['name']!,
        email: result['email']!,
        title: result['title']!,
        industry: result['industry']!,
        website: result['website']!,
        sourceUrl: result['source']!,
      );
      await _refreshLeads();
      _message('Lead saved to Supabase');
    } on PostgrestException catch (error) {
      _message(error.message);
    } on AuthException catch (error) {
      _message(error.message);
    }
  }

  Widget _leadInput(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  Future<void> _openCampaignSettings() async {
    final campaign = _campaign;
    if (campaign == null) {
      _message('Your campaign is not ready yet. Retry loading the workspace.');
      return;
    }
    final name = TextEditingController(text: campaign.name);
    final product = TextEditingController(text: campaign.productDescription);
    final icp = TextEditingController(text: campaign.idealCustomerProfile);
    Map<String, String>? values;
    try {
      values = await showDialog<Map<String, String>>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Campaign settings'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: name,
                    decoration: const InputDecoration(
                      labelText: 'Campaign name',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: product,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'What do you offer?',
                      hintText: 'Describe your product or service',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: icp,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Ideal customer profile',
                      hintText: 'Industry, size, location, roles, or needs',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, {
                'name': name.text.trim(),
                'product': product.text.trim(),
                'icp': icp.text.trim(),
              }),
              child: const Text('Save campaign'),
            ),
          ],
        ),
      );
    } finally {
      name.dispose();
      product.dispose();
      icp.dispose();
    }
    if (values == null) return;
    try {
      final updated = await _repository.saveCampaign(
        Campaign(
          id: campaign.id,
          name: values['name']!.isEmpty ? 'My campaign' : values['name']!,
          productDescription: values['product']!,
          idealCustomerProfile: values['icp']!,
        ),
      );
      if (mounted) setState(() => _campaign = updated);
      _message('Campaign settings saved');
    } on PostgrestException catch (error) {
      _message(error.message);
    }
  }

  Future<void> _updateDisplayName() async {
    final controller = TextEditingController(text: _displayName);
    final formKey = GlobalKey<FormState>();
    String? newName;
    try {
      newName = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Update display name'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Full name'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter your name.'
                  : null,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.pop(dialogContext, controller.text.trim());
                }
              },
              child: const Text('Save name'),
            ),
          ],
        ),
      );
    } finally {
      controller.dispose();
    }
    final displayName = newName;
    if (displayName == null) return;

    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(data: {'full_name': displayName}),
      );
      if (mounted) setState(() => _displayName = displayName);
      _message('Display name updated');
    } on AuthException catch (error) {
      _message(error.message);
    }
  }

  Future<void> _refreshLeads() async {
    final campaign = _campaign;
    if (campaign == null) return;
    final leads = await _repository.loadLeads(campaign.id);
    if (mounted) setState(() => _leads = leads);
  }

  void _showDetails(Lead lead) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 30),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                lead.name.isEmpty ? lead.company : lead.name,
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              Text(
                lead.company,
                style: const TextStyle(color: AppColors.muted),
              ),
              const Divider(height: 28),
              Text('Email: ${_displayValue(lead.email)}'),
              Text('Title: ${_displayValue(lead.title)}'),
              Text('Industry: ${_displayValue(lead.industry)}'),
              Text('Website: ${_displayValue(lead.website)}'),
              Text('Source: ${_displayValue(lead.sourceUrl)}'),
              const SizedBox(height: 16),
              DropdownButtonFormField<LeadStatus>(
                initialValue: lead.status,
                decoration: const InputDecoration(labelText: 'Lead status'),
                items: LeadStatus.values
                    .map(
                      (status) => DropdownMenuItem(
                        value: status,
                        child: Text(statusText(status)),
                      ),
                    )
                    .toList(),
                onChanged: (status) {
                  if (status != null && status != lead.status) {
                    Navigator.pop(sheetContext);
                    _changeStatus(lead, status);
                  }
                },
              ),
              const SizedBox(height: 14),
              if (lead.score != null) ...[
                Text('AI fit score: ${lead.score}/100'),
                const SizedBox(height: 6),
                Text(lead.scoreRationale),
              ],
              if (lead.aiSummary.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'Company summary',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(lead.aiSummary),
              ],
              if (lead.coldEmail.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'Outreach draft · review before sending',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(lead.coldEmail),
              ],
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isAnalyzing
                      ? null
                      : () {
                          Navigator.pop(sheetContext);
                          _analyzeLead(lead);
                        },
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(
                    _isAnalyzing ? 'Analyzing...' : 'Analyze with AI',
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'AI suggestions use only the details you entered and should be checked before use.',
                style: TextStyle(color: AppColors.muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _displayValue(String value) => value.isEmpty ? 'Not provided' : value;

  Future<void> _changeStatus(Lead lead, LeadStatus status) async {
    try {
      await _repository.updateStatus(lead, status);
      await _refreshLeads();
      _message('Lead status updated');
    } on PostgrestException catch (error) {
      _message(error.message);
    }
  }

  Future<void> _analyzeLead(Lead lead) async {
    final campaign = _campaign;
    if (campaign == null) {
      _message('Your campaign is not ready yet.');
      return;
    }
    if (campaign.productDescription.isEmpty ||
        campaign.idealCustomerProfile.isEmpty) {
      _message(
        'Add your offer and ideal customer profile in Campaign settings.',
      );
      return;
    }
    setState(() => _isAnalyzing = true);
    try {
      await _repository.analyzeLead(lead.id);
      await _refreshLeads();
      _message(
        'AI analysis saved. Review the score and draft before using them.',
      );
    } on FunctionException catch (error) {
      final details = error.details;
      final message = details is Map && details['error'] is String
          ? details['error'] as String
          : error.toString();
      _message(message);
    } on PostgrestException catch (error) {
      _message(error.message);
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  Future<void> _export() async {
    final csv = [
      'Contact,Company,Status,Fit score,Email,Title,Industry,Website,Source,AI rationale,AI summary,Outreach draft',
      ..._leads.map(
        (lead) => [
          lead.name,
          lead.company,
          statusText(lead.status),
          lead.score?.toString() ?? '',
          lead.email,
          lead.title,
          lead.industry,
          lead.website,
          lead.sourceUrl,
          lead.scoreRationale,
          lead.aiSummary,
          lead.coldEmail,
        ].map(_csv).join(','),
      ),
    ].join('\r\n');
    await FileSaver.instance.saveAs(
      name: 'leads_mvp',
      bytes: Uint8List.fromList(utf8.encode(csv)),
      fileExtension: 'csv',
      mimeType: MimeType.csv,
    );
    _message('Lead sheet exported');
  }

  String _csv(String value) => '"${value.replaceAll('"', '""')}"';

  void _message(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
