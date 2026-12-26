-- MNHS Valentine's Website — Phase 2 security foundation
-- Apply this migration once in the Supabase SQL Editor.
-- This creates the database foundation only; it does NOT create student logins,
-- payment processing, romantic matching, or private student chat.

begin;

create extension if not exists pgcrypto;

do $$ begin
  create type public.app_role as enum ('student', 'admin');
exception when duplicate_object then null; end $$;

do $$ begin
  create type public.membership_type as enum ('standard', 'vip');
exception when duplicate_object then null; end $$;

do $$ begin
  create type public.account_status as enum ('active', 'suspended', 'disabled');
exception when duplicate_object then null; end $$;

do $$ begin
  create type public.payment_status as enum ('unpaid', 'paid', 'waived', 'refunded');
exception when duplicate_object then null; end $$;

do $$ begin
  create type public.distribution_status as enum ('not_distributed', 'distributed', 'reset_required');
exception when duplicate_object then null; end $$;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  app_role public.app_role not null default 'student',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.student_accounts (
  id uuid primary key default gen_random_uuid(),
  auth_user_id uuid unique references auth.users(id) on delete set null,
  account_id text not null unique,
  display_name text not null,
  membership_type public.membership_type not null default 'standard',
  account_status public.account_status not null default 'active',
  payment_status public.payment_status not null default 'unpaid',
  distribution_status public.distribution_status not null default 'not_distributed',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint student_account_id_format check (account_id ~ '^[A-Z]-[0-9]{3,}$')
);

create table if not exists public.manual_payment_records (
  id uuid primary key default gen_random_uuid(),
  student_account_id uuid not null references public.student_accounts(id) on delete restrict,
  amount numeric(10,2) not null check (amount >= 0),
  payment_status public.payment_status not null default 'paid',
  received_by uuid references auth.users(id) on delete set null,
  received_at timestamptz not null default now(),
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.account_distribution_records (
  id uuid primary key default gen_random_uuid(),
  student_account_id uuid not null references public.student_accounts(id) on delete restrict,
  distributed_by uuid references auth.users(id) on delete set null,
  distributed_at timestamptz not null default now(),
  method text,
  notes text
);

create table if not exists public.news_posts (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  body text not null,
  is_published boolean not null default false,
  published_at timestamptz,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.event_settings (
  setting_key text primary key,
  setting_value jsonb not null default '{}'::jsonb,
  updated_by uuid references auth.users(id) on delete set null,
  updated_at timestamptz not null default now()
);

create table if not exists public.activity_categories (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  description text,
  is_enabled boolean not null default true,
  vip_only boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.activity_preferences (
  id uuid primary key default gen_random_uuid(),
  student_account_id uuid not null references public.student_accounts(id) on delete cascade,
  activity_id uuid not null references public.activity_categories(id) on delete cascade,
  opted_in boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(student_account_id, activity_id)
);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  student_account_id uuid not null references public.student_accounts(id) on delete cascade,
  title text not null,
  body text not null,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.audit_logs (
  id bigint generated always as identity primary key,
  actor_user_id uuid references auth.users(id) on delete set null,
  action text not null,
  target_type text,
  target_id text,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_student_accounts_auth_user_id on public.student_accounts(auth_user_id);
create index if not exists idx_student_accounts_account_id on public.student_accounts(account_id);
create index if not exists idx_news_posts_published on public.news_posts(is_published, published_at desc);
create index if not exists idx_notifications_student_created on public.notifications(student_account_id, created_at desc);
create index if not exists idx_activity_preferences_student on public.activity_preferences(student_account_id);

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.app_role = 'admin'
  );
$$;

create or replace function public.current_student_account_id()
returns uuid
language sql
stable
security definer
set search_path = public
as $$
  select sa.id
  from public.student_accounts sa
  where sa.auth_user_id = auth.uid()
  limit 1;
$$;

create or replace function public.current_student_is_vip()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.student_accounts sa
    where sa.auth_user_id = auth.uid()
      and sa.membership_type = 'vip'
      and sa.account_status = 'active'
  );
$$;

alter table public.profiles enable row level security;
alter table public.student_accounts enable row level security;
alter table public.manual_payment_records enable row level security;
alter table public.account_distribution_records enable row level security;
alter table public.news_posts enable row level security;
alter table public.event_settings enable row level security;
alter table public.activity_categories enable row level security;
alter table public.activity_preferences enable row level security;
alter table public.notifications enable row level security;
alter table public.audit_logs enable row level security;

drop policy if exists "profiles_select_own_or_admin" on public.profiles;
create policy "profiles_select_own_or_admin" on public.profiles
for select to authenticated
using (id = auth.uid() or public.is_admin());

drop policy if exists "profiles_admin_manage" on public.profiles;
create policy "profiles_admin_manage" on public.profiles
for all to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "student_accounts_select_own_or_admin" on public.student_accounts;
create policy "student_accounts_select_own_or_admin" on public.student_accounts
for select to authenticated
using (auth_user_id = auth.uid() or public.is_admin());

drop policy if exists "student_accounts_admin_manage" on public.student_accounts;
create policy "student_accounts_admin_manage" on public.student_accounts
for all to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "payments_admin_only" on public.manual_payment_records;
create policy "payments_admin_only" on public.manual_payment_records
for all to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "distribution_admin_only" on public.account_distribution_records;
create policy "distribution_admin_only" on public.account_distribution_records
for all to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "published_news_read" on public.news_posts;
create policy "published_news_read" on public.news_posts
for select to authenticated
using (is_published = true or public.is_admin());

drop policy if exists "news_admin_manage" on public.news_posts;
create policy "news_admin_manage" on public.news_posts
for all to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "event_settings_admin_only" on public.event_settings;
create policy "event_settings_admin_only" on public.event_settings
for all to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "enabled_activities_read" on public.activity_categories;
create policy "enabled_activities_read" on public.activity_categories
for select to authenticated
using ((is_enabled = true and (vip_only = false or public.current_student_is_vip())) or public.is_admin());

drop policy if exists "activities_admin_manage" on public.activity_categories;
create policy "activities_admin_manage" on public.activity_categories
for all to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "preferences_read_own_or_admin" on public.activity_preferences;
create policy "preferences_read_own_or_admin" on public.activity_preferences
for select to authenticated
using (student_account_id = public.current_student_account_id() or public.is_admin());

drop policy if exists "preferences_insert_own" on public.activity_preferences;
create policy "preferences_insert_own" on public.activity_preferences
for insert to authenticated
with check (
  student_account_id = public.current_student_account_id()
  and exists (
    select 1 from public.activity_categories ac
    where ac.id = activity_id
      and ac.is_enabled = true
      and (ac.vip_only = false or public.current_student_is_vip())
  )
);

drop policy if exists "preferences_update_own" on public.activity_preferences;
create policy "preferences_update_own" on public.activity_preferences
for update to authenticated
using (student_account_id = public.current_student_account_id())
with check (
  student_account_id = public.current_student_account_id()
  and exists (
    select 1 from public.activity_categories ac
    where ac.id = activity_id
      and ac.is_enabled = true
      and (ac.vip_only = false or public.current_student_is_vip())
  )
);

drop policy if exists "preferences_admin_manage" on public.activity_preferences;
create policy "preferences_admin_manage" on public.activity_preferences
for all to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "notifications_read_own_or_admin" on public.notifications;
create policy "notifications_read_own_or_admin" on public.notifications
for select to authenticated
using (student_account_id = public.current_student_account_id() or public.is_admin());

drop policy if exists "notifications_update_own" on public.notifications;
create policy "notifications_update_own" on public.notifications
for update to authenticated
using (student_account_id = public.current_student_account_id())
with check (student_account_id = public.current_student_account_id());

drop policy if exists "notifications_admin_manage" on public.notifications;
create policy "notifications_admin_manage" on public.notifications
for all to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "audit_logs_admin_only" on public.audit_logs;
create policy "audit_logs_admin_only" on public.audit_logs
for all to authenticated
using (public.is_admin())
with check (public.is_admin());

-- Seed the initial activity catalogue. These are opt-in school activities,
-- not romantic matching or private messaging features.
insert into public.activity_categories (name, description, vip_only, is_enabled)
values
  ('Valentine''s Challenge', 'Optional school-approved event challenge.', false, true),
  ('Love Letter Exchange', 'Optional moderated letter activity.', false, true),
  ('Photo Booth', 'Optional event photo booth activity.', true, true),
  ('Blind Dance', 'Optional supervised event dance activity.', true, true),
  ('Blind Date', 'Disabled pending separate school safety review.', true, false),
  ('Virtual Wedding', 'Disabled pending separate school safety review; entertainment-only, not legal.', true, false)
on conflict (name) do nothing;

commit;
