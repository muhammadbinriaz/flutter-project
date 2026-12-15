create extension if not exists pgcrypto;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create table public.campaigns (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null default 'My first campaign',
  product_description text not null default '',
  ideal_customer_profile text not null default '',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, owner_id)
);

create unique index campaigns_one_active_per_owner
  on public.campaigns (owner_id)
  where is_active;

create table public.leads (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  campaign_id uuid not null,
  company_name text not null,
  contact_name text not null default '',
  email text not null default '',
  title text not null default '',
  industry text not null default '',
  website text not null default '',
  source_url text not null default '',
  status text not null default 'new'
    check (status in ('new', 'contacted', 'qualified', 'not_fit')),
  fit_score smallint
    check (fit_score is null or fit_score between 0 and 100),
  score_rationale text not null default '',
  ai_summary text not null default '',
  outreach_draft text not null default '',
  analyzed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (campaign_id, owner_id)
    references public.campaigns(id, owner_id) on delete cascade,
  unique (id, owner_id)
);

create index leads_owner_campaign_created_idx
  on public.leads (owner_id, campaign_id, created_at desc);

create table public.lead_activities (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  lead_id uuid not null,
  activity_type text not null
    check (activity_type in ('created', 'status_changed', 'ai_analyzed')),
  notes text not null default '',
  created_at timestamptz not null default now(),
  foreign key (lead_id, owner_id)
    references public.leads(id, owner_id) on delete cascade
);

create index lead_activities_owner_lead_created_idx
  on public.lead_activities (owner_id, lead_id, created_at desc);

create or replace function public.capture_lead_activity()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if tg_op = 'INSERT' then
    insert into public.lead_activities (owner_id, lead_id, activity_type, notes)
    values (new.owner_id, new.id, 'created', 'Lead added to campaign.');
  elsif new.status is distinct from old.status then
    insert into public.lead_activities (owner_id, lead_id, activity_type, notes)
    values (
      new.owner_id,
      new.id,
      'status_changed',
      'Status changed from ' || old.status || ' to ' || new.status || '.'
    );
  elsif new.analyzed_at is distinct from old.analyzed_at then
    insert into public.lead_activities (owner_id, lead_id, activity_type, notes)
    values (
      new.owner_id,
      new.id,
      'ai_analyzed',
      'AI fit score and outreach draft generated.'
    );
  end if;
  return new;
end;
$$;

create trigger campaigns_set_updated_at
before update on public.campaigns
for each row execute function public.set_updated_at();

create trigger leads_set_updated_at
before update on public.leads
for each row execute function public.set_updated_at();

create trigger leads_capture_activity
after insert or update on public.leads
for each row execute function public.capture_lead_activity();

alter table public.campaigns enable row level security;
alter table public.leads enable row level security;
alter table public.lead_activities enable row level security;

create policy "Users manage their own campaigns"
  on public.campaigns for all to authenticated
  using (owner_id = (select auth.uid()))
  with check (owner_id = (select auth.uid()));

create policy "Users manage their own leads"
  on public.leads for all to authenticated
  using (owner_id = (select auth.uid()))
  with check (owner_id = (select auth.uid()));

create policy "Users read their own lead activities"
  on public.lead_activities for select to authenticated
  using (owner_id = (select auth.uid()));

grant select, insert, update, delete
  on public.campaigns, public.leads to authenticated;
grant select on public.lead_activities to authenticated;
