-- Clique Certo | Supabase / PostgreSQL
-- Execute no SQL Editor do projeto Supabase.

create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create or replace function public.is_cc_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.admin_users
    where user_id = auth.uid()
  );
$$;

create table if not exists public.leads (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 2 and 120),
  email text not null check (char_length(email) between 5 and 254),
  phone text,
  service_interest text,
  message text not null check (char_length(message) between 5 and 5000),
  status text not null default 'novo'
    check (status in ('novo','em_atendimento','proposta_enviada','convertido','arquivado')),
  source text not null default 'site',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  slug text unique,
  category text,
  description text,
  image_url text,
  project_url text,
  featured boolean not null default false,
  published boolean not null default false,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.services (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  icon text,
  published boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  lead_id uuid references public.leads(id) on delete set null,
  subject text,
  body text not null,
  direction text not null default 'inbound' check (direction in ('inbound','outbound','internal')),
  created_at timestamptz not null default now()
);

create table if not exists public.site_settings (
  key text primary key,
  value jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

create index if not exists leads_created_at_idx on public.leads(created_at desc);
create index if not exists leads_status_idx on public.leads(status);
create index if not exists projects_published_order_idx on public.projects(published, sort_order);
create index if not exists services_published_order_idx on public.services(published, sort_order);
create index if not exists messages_lead_idx on public.messages(lead_id, created_at desc);

alter table public.admin_users enable row level security;
alter table public.leads enable row level security;
alter table public.projects enable row level security;
alter table public.services enable row level security;
alter table public.messages enable row level security;
alter table public.site_settings enable row level security;

drop policy if exists "Admins can read admin list" on public.admin_users;
create policy "Admins can read admin list" on public.admin_users
  for select to authenticated using (public.is_cc_admin());

drop policy if exists "Public can submit leads" on public.leads;
create policy "Public can submit leads" on public.leads
  for insert to anon, authenticated
  with check (
    char_length(name) between 2 and 120
    and char_length(email) between 5 and 254
    and char_length(message) between 5 and 5000
    and status = 'novo'
    and source = 'site'
  );

drop policy if exists "Admins manage leads" on public.leads;
create policy "Admins manage leads" on public.leads
  for all to authenticated using (public.is_cc_admin())
  with check (public.is_cc_admin());

drop policy if exists "Public reads published projects" on public.projects;
create policy "Public reads published projects" on public.projects
  for select to anon, authenticated using (published = true or public.is_cc_admin());

drop policy if exists "Admins manage projects" on public.projects;
create policy "Admins manage projects" on public.projects
  for all to authenticated using (public.is_cc_admin())
  with check (public.is_cc_admin());

drop policy if exists "Public reads published services" on public.services;
create policy "Public reads published services" on public.services
  for select to anon, authenticated using (published = true or public.is_cc_admin());

drop policy if exists "Admins manage services" on public.services;
create policy "Admins manage services" on public.services
  for all to authenticated using (public.is_cc_admin())
  with check (public.is_cc_admin());

drop policy if exists "Admins manage messages" on public.messages;
create policy "Admins manage messages" on public.messages
  for all to authenticated using (public.is_cc_admin())
  with check (public.is_cc_admin());

drop policy if exists "Admins manage settings" on public.site_settings;
create policy "Admins manage settings" on public.site_settings
  for all to authenticated using (public.is_cc_admin())
  with check (public.is_cc_admin());

-- Depois de criar um usuário em Authentication > Users, execute:
-- insert into public.admin_users (user_id)
-- select id from auth.users where email = 'SEU_EMAIL_DE_ADMIN';
