-- Caller Log – database setup.
-- Run this ONCE in Supabase: SQL Editor → New query → paste everything → Run.
-- Before running, put the e-mail addresses of everyone who may use the app at the bottom.

-- 1. The calls table ---------------------------------------------------------
create table if not exists public.calls (
  id          uuid primary key default gen_random_uuid(),
  date        date,
  caller      text not null default '',
  info        text not null default '',
  mail_to     text not null default '',
  status      text not null default '',
  notes       text not null default '',
  created_by  text default (auth.jwt() ->> 'email'),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  imported    boolean not null default false      -- true for rows imported from the old CSV
);
create index if not exists calls_date_idx on public.calls (date);

create or replace function public.touch_updated_at() returns trigger
language plpgsql as $$ begin new.updated_at = now(); return new; end $$;
drop trigger if exists calls_touch on public.calls;
create trigger calls_touch before update on public.calls
  for each row execute function public.touch_updated_at();

-- 2. Who may use the app -----------------------------------------------------
-- Logging in alone is not enough: only e-mails in this list can see or change calls.
create table if not exists public.team_members (email text primary key);
alter table public.team_members enable row level security;   -- no policies: not readable from the app

create or replace function public.is_team_member() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.team_members
                 where lower(email) = lower(auth.jwt() ->> 'email'));
$$;

alter table public.calls enable row level security;
drop policy if exists "team read"   on public.calls;
drop policy if exists "team insert" on public.calls;
drop policy if exists "team update" on public.calls;
drop policy if exists "team delete" on public.calls;
create policy "team read"   on public.calls for select to authenticated using (public.is_team_member());
create policy "team insert" on public.calls for insert to authenticated with check (public.is_team_member());
create policy "team update" on public.calls for update to authenticated using (public.is_team_member()) with check (public.is_team_member());
create policy "team delete" on public.calls for delete to authenticated using (public.is_team_member());

-- Signed-in users may use the table (the policies above still limit it to the team).
-- Newer Supabase projects don't grant this automatically.
grant select, insert, update, delete on public.calls to authenticated;

-- 3. Live updates between users ----------------------------------------------
do $$ begin
  alter publication supabase_realtime add table public.calls;
exception when duplicate_object then null; end $$;

-- 4. Team members: replace with your real e-mail addresses -------------------
insert into public.team_members (email) values
  ('first.person@example.com'),
  ('second.person@example.com')
on conflict do nothing;

-- To add someone later, run only:
--   insert into public.team_members (email) values ('new.person@example.com');
-- To remove someone:
--   delete from public.team_members where email = 'old.person@example.com';
