-- Caller Log – JLL offices (dropdown in "Mail To" for resi calls).
-- Run ONCE in Supabase: SQL Editor → New query → paste → Run. Running it again keeps what you entered.
-- Safe for the current app: it only adds a table, nothing is changed or removed.
-- Names and addresses are from JLL's public office page. E-mail addresses are NOT in this file (this repository
-- is public): enter them in Supabase → Table Editor → offices → column "email".
-- With an e-mail, picking the office puts the e-mail into Mail To; without one, the office name.

create table if not exists public.offices (
  name    text primary key,
  address text not null default '',
  email   text not null default ''
);
alter table public.offices add column if not exists listing_name text not null default '';  -- how JLL's listings call it ("JLL - …")
alter table public.offices add column if not exists lat double precision;                     -- position, to find the nearest office
alter table public.offices add column if not exists lon double precision;

alter table public.offices enable row level security;
drop policy if exists "team read" on public.offices;
create policy "team read" on public.offices for select to authenticated using (public.is_team_member());
grant select on public.offices to authenticated;

-- London Head Office has no position on purpose: it is in the list, but never suggested (same address as London City)
insert into public.offices (name, address, listing_name, lat, lon) values
  ('Battersea and Nine Elms', 'Unit C1, London, SW11 8DG',                           'Nine Elms',              51.482097, -0.138083),
  ('Canary Wharf',            '11 Westferry Circus, London, E14 4HE',                'Canary Wharf',           51.505921, -0.025535),
  ('Chelsea & Knightsbridge', '2 Cale St, London, SW3 3QU',                          'Chelsea',                51.490698, -0.166874),
  ('Crouch End',              'Alington House, 1 Mary Neuner Road, London, N8 0ER',  'North London',           51.592290, -0.113686),
  ('Finsbury Park',           'Unit B, Parkway Apartments, London, N4 2BL',          'North London',           51.570974, -0.090137),
  ('Greenwich',               '22 College Approach, London, SE10 9HY',               'Greenwich',              51.482054, -0.009557),
  ('Kensington',              '387 Kensington High Street, London, W14 8QA',         'Kensington High Street', 51.496120, -0.206391),
  ('Kew Bridge',              'Unit 1, Lily House, London, TW8 0JA',                 'Kew Bridge',             51.490506, -0.291168),
  ('London City',             '1 Broadgate, London, EC2M 2QS',                       'London (City)',          51.518838, -0.083137),
  ('London Head Office',      '1 Broadgate, London, EC2M 2QS',                       '',                       null,      null),
  ('Mayfair',                 'Nash House, London, W1S 1FE',                         'Mayfair',                51.512722, -0.143478),
  ('Stratford',               'Unex Tower, London, E15 1DA',                         'Stratford',              51.540028, -0.001432)
on conflict (name) do update set listing_name = excluded.listing_name, lat = excluded.lat, lon = excluded.lon;
