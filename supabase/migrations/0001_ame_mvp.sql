-- AME MVP Schema Migration (Japan + South Korea)
-- Apply in Supabase SQL editor or via migrations.
-- NOTE: Uses UUIDs and RLS policies suitable for Supabase Auth.

create extension if not exists "uuid-ossp";

-- =========================
-- Core tables
-- =========================

create table if not exists public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  company_name text,
  website text,
  created_at timestamptz not null default now()
);

create type public.country_code as enum ('JP', 'KR');
create type public.brief_status as enum ('draft','submitted','analyst_running','report_ready','active','paused','archived');
create type public.pod_state as enum ('active','intensifying','monitoring','paused','archived');
create type public.prospect_status as enum ('pending','active','replied','meeting_booked','unsubscribed','bounced','suppressed');
create type public.activity_status as enum ('scheduled','sent','opened','replied','bounced','failed','cancelled');
create type public.deployment_strategy as enum ('SPRINT'); -- MVP: single mode
create type public.reply_classification as enum ('positive','neutral','deferral','negative','unknown');

create table if not exists public.market_briefs (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.users(id) on delete cascade,

  country public.country_code not null,
  vertical text,
  buyer_persona text,
  deal_size_range text,
  primary_goal text,
  timeline text,
  brand_voice_sample text,
  proof_assets_json jsonb not null default '{}'::jsonb,

  deployment_strategy public.deployment_strategy not null default 'SPRINT',
  status public.brief_status not null default 'draft',
  pod_state public.pod_state not null default 'active',

  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.market_reports (
  id uuid primary key default uuid_generate_v4(),
  brief_id uuid not null references public.market_briefs(id) on delete cascade,

  vertical_scan_text text,
  icp_analysis_json jsonb not null default '{}'::jsonb,
  competitive_messaging_json jsonb not null default '{}'::jsonb,
  partner_brief_text text,

  trust_friction_level text,
  trust_asset_gaps_json jsonb not null default '{}'::jsonb,
  focus_plan_30d_json jsonb not null default '{}'::jsonb,

  -- Confidence model outputs (snapshot at generation time)
  confidence_index int,
  confidence_level text,
  trend_state text,
  enterprise_engagement text,

  readiness_score int,
  generated_at timestamptz not null default now()
);

create table if not exists public.country_boilerplate (
  id uuid primary key default uuid_generate_v4(),
  country_code public.country_code not null,
  section text not null,
  content_json jsonb not null default '{}'::jsonb,
  last_updated timestamptz not null default now(),
  unique(country_code, section)
);

create table if not exists public.prospects (
  id uuid primary key default uuid_generate_v4(),
  brief_id uuid not null references public.market_briefs(id) on delete cascade,

  company_name text not null,
  contact_name text,
  email text not null,
  title text,
  linkedin_url text,

  status public.prospect_status not null default 'pending',
  created_at timestamptz not null default now()
);

-- Sequences generated per market brief
create table if not exists public.sequences (
  id uuid primary key default uuid_generate_v4(),
  brief_id uuid not null references public.market_briefs(id) on delete cascade,

  strategy text not null default 'SPRINT',
  vertical text,
  language text, -- 'ja' or 'ko'
  tone text,

  -- 6-step MVP
  email_1_subject text, email_1_body text,
  email_2_subject text, email_2_body text,
  email_3_subject text, email_3_body text,
  email_4_subject text, email_4_body text,
  email_5_subject text, email_5_body text,
  email_6_subject text, email_6_body text,

  generated_by_model text,
  created_at timestamptz not null default now()
);

-- Outbound tracking
create table if not exists public.outbound_activity (
  id uuid primary key default uuid_generate_v4(),
  prospect_id uuid not null references public.prospects(id) on delete cascade,
  sequence_id uuid not null references public.sequences(id) on delete cascade,

  step_number int not null,
  scheduled_for timestamptz,
  status public.activity_status not null default 'scheduled',

  message_id text, -- provider message id
  sent_at timestamptz,
  opened_at timestamptz,
  replied_at timestamptz,
  bounce_at timestamptz,
  unsubscribed_at timestamptz,

  reply_classification public.reply_classification not null default 'unknown',
  reply_summary text,

  created_at timestamptz not null default now()
);

-- Confidence recomputation snapshots (optional but useful)
create table if not exists public.readiness_scores (
  id uuid primary key default uuid_generate_v4(),
  brief_id uuid not null references public.market_briefs(id) on delete cascade,

  calculated_at timestamptz not null default now(),

  open_rate numeric,
  reply_rate numeric,
  positive_reply_pct numeric,
  meetings_booked int,

  enterprise_engagement text,
  trend_state text,
  confidence_index int,
  confidence_level text,

  composite_score int,
  allocation_focus text
);

-- Deliverability / domain status per user
create table if not exists public.sending_domains (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.users(id) on delete cascade,

  domain text not null,
  resend_domain_id text,

  verified boolean not null default false,
  spf_ok boolean not null default false,
  dkim_ok boolean not null default false,
  dmarc_present boolean not null default false,

  warmup_state_json jsonb not null default '{}'::jsonb,

  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  unique(user_id, domain)
);

-- =========================
-- Triggers
-- =========================

create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_market_briefs_updated on public.market_briefs;
create trigger trg_market_briefs_updated
before update on public.market_briefs
for each row execute procedure public.set_updated_at();

drop trigger if exists trg_sending_domains_updated on public.sending_domains;
create trigger trg_sending_domains_updated
before update on public.sending_domains
for each row execute procedure public.set_updated_at();

-- =========================
-- Row Level Security (RLS)
-- =========================
alter table public.users enable row level security;
alter table public.market_briefs enable row level security;
alter table public.market_reports enable row level security;
alter table public.country_boilerplate enable row level security;
alter table public.prospects enable row level security;
alter table public.sequences enable row level security;
alter table public.outbound_activity enable row level security;
alter table public.readiness_scores enable row level security;
alter table public.sending_domains enable row level security;

-- Users: owner can read/update their profile
drop policy if exists "users_select_own" on public.users;
create policy "users_select_own" on public.users
for select using (auth.uid() = id);

drop policy if exists "users_update_own" on public.users;
create policy "users_update_own" on public.users
for update using (auth.uid() = id);

drop policy if exists "users_insert_self" on public.users;
create policy "users_insert_self" on public.users
for insert with check (auth.uid() = id);

-- Market briefs: owner access
drop policy if exists "briefs_owner_all" on public.market_briefs;
create policy "briefs_owner_all" on public.market_briefs
for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Market reports: via brief ownership
drop policy if exists "reports_select_owner" on public.market_reports;
create policy "reports_select_owner" on public.market_reports
for select using (
  exists (
    select 1 from public.market_briefs b
    where b.id = market_reports.brief_id and b.user_id = auth.uid()
  )
);

drop policy if exists "reports_write_owner" on public.market_reports;
create policy "reports_write_owner" on public.market_reports
for insert with check (
  exists (
    select 1 from public.market_briefs b
    where b.id = market_reports.brief_id and b.user_id = auth.uid()
  )
);

drop policy if exists "reports_update_owner" on public.market_reports;
create policy "reports_update_owner" on public.market_reports
for update using (
  exists (
    select 1 from public.market_briefs b
    where b.id = market_reports.brief_id and b.user_id = auth.uid()
  )
);

-- Boilerplate: readable by authenticated users
drop policy if exists "boilerplate_select_all_authed" on public.country_boilerplate;
create policy "boilerplate_select_all_authed" on public.country_boilerplate
for select using (auth.role() = 'authenticated');

-- Prospects: via brief ownership
drop policy if exists "prospects_owner_all" on public.prospects;
create policy "prospects_owner_all" on public.prospects
for all using (
  exists (
    select 1 from public.market_briefs b
    where b.id = prospects.brief_id and b.user_id = auth.uid()
  )
) with check (
  exists (
    select 1 from public.market_briefs b
    where b.id = prospects.brief_id and b.user_id = auth.uid()
  )
);

-- Sequences: via brief ownership
drop policy if exists "sequences_owner_all" on public.sequences;
create policy "sequences_owner_all" on public.sequences
for all using (
  exists (
    select 1 from public.market_briefs b
    where b.id = sequences.brief_id and b.user_id = auth.uid()
  )
) with check (
  exists (
    select 1 from public.market_briefs b
    where b.id = sequences.brief_id and b.user_id = auth.uid()
  )
);

-- Outbound activity: via prospect->brief ownership
drop policy if exists "activity_owner_all" on public.outbound_activity;
create policy "activity_owner_all" on public.outbound_activity
for all using (
  exists (
    select 1
    from public.prospects p
    join public.market_briefs b on b.id = p.brief_id
    where p.id = outbound_activity.prospect_id
      and b.user_id = auth.uid()
  )
) with check (
  exists (
    select 1
    from public.prospects p
    join public.market_briefs b on b.id = p.brief_id
    where p.id = outbound_activity.prospect_id
      and b.user_id = auth.uid()
  )
);

-- Readiness scores: via brief ownership
drop policy if exists "readiness_owner_all" on public.readiness_scores;
create policy "readiness_owner_all" on public.readiness_scores
for all using (
  exists (
    select 1 from public.market_briefs b
    where b.id = readiness_scores.brief_id and b.user_id = auth.uid()
  )
) with check (
  exists (
    select 1 from public.market_briefs b
    where b.id = readiness_scores.brief_id and b.user_id = auth.uid()
  )
);

-- Sending domains: owner access
drop policy if exists "domains_owner_all" on public.sending_domains;
create policy "domains_owner_all" on public.sending_domains
for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
