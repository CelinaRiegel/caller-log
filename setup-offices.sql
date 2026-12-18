-- Caller Log – JLL offices (dropdown in "Mail To" for resi calls).
-- Run ONCE in Supabase: SQL Editor → New query → paste → Run. Running it again is fine.
-- Safe for the current app: it only adds a table, nothing is changed or removed.
-- Names and addresses are from JLL's public office page. Picking an office puts its name into Mail To.

create table if not exists public.offices (
  name         text primary key,
  address      text not null default '',
  listing_name text not null default ''    -- how JLL's listings call it ("JLL - …")
);

alter table public.offices enable row level security;
drop policy if exists "team read" on public.offices;
create policy "team read" on public.offices for select to authenticated using (public.is_team_member());
grant select on public.offices to authenticated;

insert into public.offices (name, address, listing_name) values
  ('Battersea and Nine Elms', 'Unit C1, London, SW11 8DG',                           'Nine Elms'),
  ('Canary Wharf',            '11 Westferry Circus, London, E14 4HE',                'Canary Wharf'),
  ('Chelsea & Knightsbridge', '2 Cale St, London, SW3 3QU',                          'Chelsea'),
  ('Crouch End',              'Alington House, 1 Mary Neuner Road, London, N8 0ER',  'North London'),
  ('Finsbury Park',           'Unit B, Parkway Apartments, London, N4 2BL',          'North London'),
  ('Greenwich',               '22 College Approach, London, SE10 9HY',               'Greenwich'),
  ('Kensington',              '387 Kensington High Street, London, W14 8QA',         'Kensington High Street'),
  ('Kew Bridge',              'Unit 1, Lily House, London, TW8 0JA',                 'Kew Bridge'),
  ('London City',             '1 Broadgate, London, EC2M 2QS',                       'London (City)'),
  ('London Head Office',      '1 Broadgate, London, EC2M 2QS',                       ''),
  ('Mayfair',                 'Nash House, London, W1S 1FE',                         'Mayfair'),
  ('Stratford',               'Unex Tower, London, E15 1DA',                         'Stratford')
on conflict (name) do update set address = excluded.address, listing_name = excluded.listing_name;
