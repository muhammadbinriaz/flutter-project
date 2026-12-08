import 'dart:convert';
import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';

import '../repository/mock_data.dart';
import '../models/models.dart';
import '../theme/theme.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final _search = TextEditingController();
  final _leads = List<Lead>.from(demoLeads);
  int _tab = 0;
  LeadStatus? _filter;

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
  int get _averageScore =>
      (_leads.fold(0, (sum, lead) => sum + lead.score) / _leads.length).round();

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
          _avatar('N'),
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
    return ListView(
      padding: const EdgeInsets.fromLTRB(25, 28, 25, 30),
      children: [
        const Text(
          'WEDNESDAY, 22 OCTOBER',
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Good morning, Alex',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        const Text("Here's what's happening with your leads."),
        const SizedBox(height: 26),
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
                '$_averageScore/100',
                'Lead quality score',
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
          ],
        ),
        const SizedBox(height: 16),
        // ..._visibleLeads.map(_leadCard),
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
        ]),
        const SizedBox(height: 16),
        _infoCard('Pipeline snapshot', [
          'Total leads: ${_leads.length}',
          'Average lead score: $_averageScore/100',
          'Qualified share: ${(_qualified * 100 / _leads.length).round()}%',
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
        _infoCard('Alex Khan', ['Lead researcher', 'Demo workspace']),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: widget.onLogout,
          icon: const Icon(Icons.logout),
          label: const Text('Log out'),
        ),
        const SizedBox(height: 16),
        _actionRow(
          Icons.bolt_outlined,
          'Lead enrichment',
          'Add mock leads to the sheet',
          _openAddLead,
        ),
        _actionRow(
          Icons.file_download_outlined,
          'Export lead sheet',
          'Download the current mock data as CSV',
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
            '$_averageScore/100',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 42,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                Expanded(
                  flex: _newCount,
                  child: Container(height: 11, color: AppColors.sky),
                ),
                Expanded(
                  flex: _contacted,
                  child: Container(height: 11, color: AppColors.amber),
                ),
                Expanded(
                  flex: _qualified,
                  child: Container(height: 11, color: AppColors.purple),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'New $_newCount  ·  Contacted $_contacted  ·  Qualified $_qualified',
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
                    lead.name,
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
              '${lead.score}',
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
      label: const Text('Add mock companies'),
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

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.border),
    );
  }

  Future<void> _openAddLead() async {
    final input = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add mock companies'),
        content: TextField(
          controller: input,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Company name, one per line',
          ),
          maxLines: 4,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, input.text),
            child: const Text('Add leads'),
          ),
        ],
      ),
    );
    input.dispose();
    if (result == null) return;
    final companies = result
        .split(RegExp(r'[\r\n,]+'))
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty);
    setState(() => _leads.insertAll(0, companies.map(mockLead)));
    _message('Mock leads added to the sheet');
  }

  void _showDetails(Lead lead) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lead.name, style: Theme.of(context).textTheme.titleLarge),
            Text(lead.company, style: const TextStyle(color: AppColors.muted)),
            const Divider(height: 28),
            Text('Email: ${lead.email}'),
            Text('Title: ${lead.title}'),
            Text('Industry: ${lead.industry}'),
            Text('Website: ${lead.website}'),
            Text('Tags: ${lead.tags.join(', ')}'),
            const SizedBox(height: 12),
            Text(
              lead.coldEmail,
              style: const TextStyle(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _export() async {
    final csv = [
      'Name,Company,Status,Score,Email,Title,Industry,Website',
      ..._leads.map(
        (lead) => [
          lead.name,
          lead.company,
          statusText(lead.status),
          lead.score.toString(),
          lead.email,
          lead.title,
          lead.industry,
          lead.website,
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