import '../models/models.dart';

const demoLeads = [
  Lead(
    name: 'Olivia Rodriguez',
    company: 'Northstar Labs',
    status: LeadStatus.qualified,
    score: 94,
    email: 'olivia@northstarlabs.example',
    title: 'VP of Operations',
    industry: 'Technology',
    website: 'northstarlabs.example',
    tags: ['High intent', 'B2B'],
    coldEmail: 'Hi Olivia, I would love to share a quick idea for Northstar Labs.',
  ),
  Lead(
    name: 'James Mitchell',
    company: 'Aperture Group',
    status: LeadStatus.newLead,
    score: 76,
    email: 'james@aperture.example',
    title: 'Managing Director',
    industry: 'Professional services',
    website: 'aperture.example',
    tags: ['Growth-ready', 'B2B'],
    coldEmail: 'Hi James, I would love to share a quick idea for Aperture Group.',
  ),
  Lead(
    name: 'Sarah Kim',
    company: 'Vercelion Studio',
    status: LeadStatus.contacted,
    score: 81,
    email: 'sarah@vercelion.example',
    title: 'Founder',
    industry: 'Design',
    website: 'vercelion.example',
    tags: ['Creative', 'B2B'],
    coldEmail: 'Hi Sarah, I would love to share a quick idea for Vercelion Studio.',
  ),
  Lead(
    name: 'Daniel Brooks',
    company: 'Evergreen Systems',
    status: LeadStatus.qualified,
    score: 91,
    email: 'daniel@evergreen.example',
    title: 'Head of Growth',
    industry: 'Software',
    website: 'evergreen.example',
    tags: ['High intent', 'SaaS'],
    coldEmail: 'Hi Daniel, I would love to share a quick idea for Evergreen Systems.',
  ),
  Lead(
    name: 'Priya Shah',
    company: 'Brightpath Health',
    status: LeadStatus.newLead,
    score: 73,
    email: 'priya@brightpath.example',
    title: 'Director of Partnerships',
    industry: 'Healthcare',
    website: 'brightpath.example',
    tags: ['Partnership fit', 'B2B'],
    coldEmail: 'Hi Priya, I would love to share a quick idea for Brightpath Health.',
  ),
  Lead(
    name: 'Marcus Lee',
    company: 'Fieldstone Works',
    status: LeadStatus.contacted,
    score: 84,
    email: 'marcus@fieldstone.example',
    title: 'Chief Executive Officer',
    industry: 'Business services',
    website: 'fieldstone.example',
    tags: ['Decision maker', 'B2B'],
    coldEmail: 'Hi Marcus, I would love to share a quick idea for Fieldstone Works.',
  ),
];

Lead mockLead(String company) {
  final clean = company.trim().replaceFirst(RegExp(r'^https?://'), '');
  final name = clean.split('/').first.split('.').first;
  final titleCase = name
      .split(RegExp(r'[-_ ]+'))
      .where((word) => word.isNotEmpty)
      .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');
  return Lead(
    name: 'Alex Morgan',
    company: titleCase.isEmpty ? 'New Company' : titleCase,
    status: LeadStatus.qualified,
    score: 86,
    email: 'alex@${name.isEmpty ? 'company' : name}.example',
    title: 'Head of Growth',
    industry: 'Technology',
    website: '${name.isEmpty ? 'company' : name}.example',
    tags: const ['High intent', 'B2B'],
    coldEmail: 'Hi Alex, I would love to share a quick idea for $titleCase.',
  );
}