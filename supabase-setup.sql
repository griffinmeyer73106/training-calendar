-- Run this once in Supabase: SQL Editor > New query > paste > Run.
-- First replace the two example emails with your dad's email and yours.

create table if not exists public.progress (
  id text primary key,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by text
);

alter table public.progress enable row level security;

-- Only these signed-in family members can read or change the progress.
drop policy if exists "family can read" on public.progress;
drop policy if exists "family can add" on public.progress;
drop policy if exists "family can update" on public.progress;

create policy "family can read" on public.progress for select to authenticated
  using ((auth.jwt() ->> 'email') in ('dad@example.com', 'you@example.com'));

create policy "family can add" on public.progress for insert to authenticated
  with check ((auth.jwt() ->> 'email') in ('dad@example.com', 'you@example.com'));

create policy "family can update" on public.progress for update to authenticated
  using ((auth.jwt() ->> 'email') in ('dad@example.com', 'you@example.com'))
  with check ((auth.jwt() ->> 'email') in ('dad@example.com', 'you@example.com'));
