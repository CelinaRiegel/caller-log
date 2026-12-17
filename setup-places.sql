-- Caller Log – London places search (📍 button in "Info" for resi calls).
-- Run ONCE in Supabase: SQL Editor → New query → paste → Run.
-- Safe for the current app: it only adds a table and a search function, nothing is changed or removed.
-- Afterwards the street / building names are imported from a CSV file (Table Editor → places → Insert → Import data from CSV).
-- The data comes from OpenStreetMap (© OpenStreetMap contributors, ODbL).

create extension if not exists pg_trgm with schema extensions;   -- typo-tolerant text search

create table if not exists public.places (
  id         bigint generated always as identity primary key,
  name       text not null,                     -- "Westfield London", "Oxford Street"
  kind       text not null default 'building',  -- street | building | shopping | area
  address    text not null default '',          -- "Ariel Way, W12 7GF" (buildings only, when known)
  area       text not null default '',          -- borough, e.g. "Hammersmith and Fulham"
  source     text not null default 'osm',       -- osm = imported, team = added in the app
  created_by text default (auth.jwt() ->> 'email'),
  created_at timestamptz not null default now()
);
create index if not exists places_name_trgm on public.places using gin (lower(name) extensions.gin_trgm_ops);

alter table public.places enable row level security;
drop policy if exists "team read"   on public.places;
drop policy if exists "team insert" on public.places;
drop policy if exists "team delete" on public.places;
-- (select …) = checked once per search instead of once per row
create policy "team read"   on public.places for select to authenticated using ((select public.is_team_member()));
-- in the app, people can only add their own entries, and only remove what they added themselves
create policy "team insert" on public.places for insert to authenticated
  with check (public.is_team_member() and source = 'team');
create policy "team delete" on public.places for delete to authenticated
  using (public.is_team_member() and source = 'team' and created_by = (auth.jwt() ->> 'email'));
grant select, insert, delete on public.places to authenticated;

-- search: names starting with the text first, then the closest matches (also with typos)
create or replace function public.search_places(q text, n int default 12)
returns table (name text, kind text, address text, area text)
language sql stable security invoker
set search_path = public, extensions
set pg_trgm.word_similarity_threshold = 0.45
as $$
  with s as (select lower(trim(q)) as t)
  select p.name, p.kind, p.address, p.area
  from public.places p, s
  where length(s.t) >= 3
    and (lower(p.name) like s.t || '%' or lower(p.name) like '%' || s.t || '%' or s.t <% lower(p.name))
  order by lower(p.name) like s.t || '%' desc,
           word_similarity(s.t, lower(p.name)) desc,
           similarity(s.t, lower(p.name)) desc,
           length(p.name), p.area
  limit least(greatest(n, 1), 30);
$$;
grant execute on function public.search_places(text, int) to authenticated;

-- To add a place by hand:  insert into public.places (name, kind, address, source) values ('The Shard', 'building', '32 London Bridge Street, SE1 9SG', 'team');
-- To see what the team added: select * from public.places where source = 'team' order by created_at desc;
