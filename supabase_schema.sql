-- Plan Guau 2.0 - esquema inicial para Supabase (PostgreSQL)
-- Ejecutar en Supabase SQL Editor después de crear el proyecto.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  avatar_url text,
  created_at timestamptz not null default now()
);
create table if not exists public.pets (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  name text not null, species text not null, breed text, birth_date date, sex text, weight_kg numeric(7,2), notes text,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.weight_entries (
  id uuid primary key default gen_random_uuid(), pet_id uuid not null references public.pets(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade, measured_on date not null, weight_kg numeric(7,2) not null check(weight_kg>0), notes text,
  created_at timestamptz not null default now()
);
create table if not exists public.care_events (
  id uuid primary key default gen_random_uuid(), pet_id uuid not null references public.pets(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade, title text not null, category text, due_at timestamptz, recurrence text, completed_at timestamptz, notes text,
  created_at timestamptz not null default now()
);
create table if not exists public.food_plans (
  id uuid primary key default gen_random_uuid(), pet_id uuid not null references public.pets(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade, food_type text, brand text, daily_amount text, schedule text, treats text, avoid_foods text, notes text,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.expenses (
  id uuid primary key default gen_random_uuid(), pet_id uuid references public.pets(id) on delete set null,
  user_id uuid not null references auth.users(id) on delete cascade, category text not null, amount numeric(10,2) not null check(amount>=0), spent_on date not null, description text,
  created_at timestamptz not null default now()
);
create table if not exists public.trips (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  title text not null, destination text, start_date date, end_date date, notes text, created_at timestamptz not null default now()
);
create table if not exists public.place_suggestions (
  id uuid primary key default gen_random_uuid(), user_id uuid references auth.users(id) on delete set null,
  name text not null, category text, town text, source_url text, pet_policy_notes text,
  status text not null default 'pending' check(status in ('pending','verified','rejected')), reviewed_at timestamptz, created_at timestamptz not null default now()
);
create table if not exists public.community_posts (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  group_name text not null default 'General', location text, body text not null, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.community_comments (
  id uuid primary key default gen_random_uuid(), post_id uuid not null references public.community_posts(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade, body text not null, created_at timestamptz not null default now()
);
create table if not exists public.caregiver_invites (
  id uuid primary key default gen_random_uuid(), owner_id uuid not null references auth.users(id) on delete cascade,
  invited_email text not null, permission text not null default 'read' check(permission in ('read','care','manage')),
  status text not null default 'pending', created_at timestamptz not null default now()
);

-- Seguridad: cada usuario solo accede a sus datos privados.
alter table public.profiles enable row level security;
alter table public.pets enable row level security;
alter table public.weight_entries enable row level security;
alter table public.care_events enable row level security;
alter table public.food_plans enable row level security;
alter table public.expenses enable row level security;
alter table public.trips enable row level security;
alter table public.place_suggestions enable row level security;
alter table public.community_posts enable row level security;
alter table public.community_comments enable row level security;
alter table public.caregiver_invites enable row level security;

drop policy if exists "profiles own rows" on public.profiles;
create policy "profiles own rows" on public.profiles for all using (auth.uid()=id) with check (auth.uid()=id);
drop policy if exists "pets own rows" on public.pets;
create policy "pets own rows" on public.pets for all using (auth.uid()=user_id) with check (auth.uid()=user_id);
drop policy if exists "weights own rows" on public.weight_entries;
create policy "weights own rows" on public.weight_entries for all using (auth.uid()=user_id) with check (auth.uid()=user_id);
drop policy if exists "care own rows" on public.care_events;
create policy "care own rows" on public.care_events for all using (auth.uid()=user_id) with check (auth.uid()=user_id);
drop policy if exists "food own rows" on public.food_plans;
create policy "food own rows" on public.food_plans for all using (auth.uid()=user_id) with check (auth.uid()=user_id);
drop policy if exists "expenses own rows" on public.expenses;
create policy "expenses own rows" on public.expenses for all using (auth.uid()=user_id) with check (auth.uid()=user_id);
drop policy if exists "trips own rows" on public.trips;
create policy "trips own rows" on public.trips for all using (auth.uid()=user_id) with check (auth.uid()=user_id);
drop policy if exists "suggestions read own or verified" on public.place_suggestions;
create policy "suggestions read own or verified" on public.place_suggestions for select using (auth.uid()=user_id or status='verified');
drop policy if exists "suggestions submit" on public.place_suggestions;
create policy "suggestions submit" on public.place_suggestions for insert with check (auth.uid()=user_id);
drop policy if exists "community read posts" on public.community_posts;
create policy "community read posts" on public.community_posts for select using (true);
drop policy if exists "community create own posts" on public.community_posts;
create policy "community create own posts" on public.community_posts for insert with check (auth.uid()=user_id);
drop policy if exists "community edit own posts" on public.community_posts;
create policy "community edit own posts" on public.community_posts for update using (auth.uid()=user_id) with check (auth.uid()=user_id);
drop policy if exists "community delete own posts" on public.community_posts;
create policy "community delete own posts" on public.community_posts for delete using (auth.uid()=user_id);
drop policy if exists "comments read" on public.community_comments;
create policy "comments read" on public.community_comments for select using (true);
drop policy if exists "comments create own" on public.community_comments;
create policy "comments create own" on public.community_comments for insert with check (auth.uid()=user_id);
drop policy if exists "comments edit own" on public.community_comments;
create policy "comments edit own" on public.community_comments for update using (auth.uid()=user_id) with check (auth.uid()=user_id);
drop policy if exists "comments delete own" on public.community_comments;
create policy "comments delete own" on public.community_comments for delete using (auth.uid()=user_id);
drop policy if exists "caregiver invite owner" on public.caregiver_invites;
create policy "caregiver invite owner" on public.caregiver_invites for all using (auth.uid()=owner_id) with check (auth.uid()=owner_id);

-- IMPORTANTE: crear buckets privados 'pet-documents' y 'trip-files' en Storage.
-- No habilitar acceso público a historiales médicos ni documentos de identificación.
