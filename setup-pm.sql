-- Caller Log – PM list (dropdown in "Mail To" for admin calls).
-- Run ONCE in Supabase: SQL Editor → New query → paste → Run.
-- Safe for the current app: it only adds a table, nothing is changed or removed.
-- The names themselves are NOT in this file (this repository is public) – they live only in the database.

create table if not exists public.pms (
  name       text primary key,
  created_by text default (auth.jwt() ->> 'email'),
  created_at timestamptz not null default now()
);

alter table public.pms enable row level security;
drop policy if exists "team read"   on public.pms;
drop policy if exists "team insert" on public.pms;
drop policy if exists "team delete" on public.pms;
create policy "team read"   on public.pms for select to authenticated using (public.is_team_member());
create policy "team insert" on public.pms for insert to authenticated with check (public.is_team_member());
create policy "team delete" on public.pms for delete to authenticated using (public.is_team_member());
grant select, insert, delete on public.pms to authenticated;

-- live updates: a name added by one person shows up for everyone
do $$ begin
  alter publication supabase_realtime add table public.pms;
exception when duplicate_object then null; end $$;

-- To add names by hand:    insert into public.pms (name) values ('First Lastname') on conflict do nothing;
-- To remove a name:        delete from public.pms where name = 'First Lastname';
