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

alter table public.offices enable row level security;
drop policy if exists "team read" on public.offices;
create policy "team read" on public.offices for select to authenticated using (public.is_team_member());
grant select on public.offices to authenticated;

insert into public.offices (name, address) values
  ('Battersea and Nine Elms', 'Unit C1, London, SW11 8DG'),
  ('Canary Wharf',            '11 Westferry Circus, London, E14 4HE'),
  ('Chelsea & Knightsbridge', '2 Cale St, London, SW3 3QU'),
  ('Crouch End',              'Alington House, 1 Mary Neuner Road, London, N8 0ER'),
  ('Finsbury Park',           'Unit B, Parkway Apartments, London, N4 2BL'),
  ('Greenwich',               '22 College Approach, London, SE10 9HY'),
  ('Kensington',              '387 Kensington High Street, London, W14 8QA'),
  ('Kew Bridge',              'Unit 1, Lily House, London, TW8 0JA'),
  ('London City',             '1 Broadgate, London, EC2M 2QS'),
  ('London Head Office',      '1 Broadgate, London, EC2M 2QS'),
  ('Mayfair',                 'Nash House, London, W1S 1FE'),
  ('Stratford',               'Unex Tower, London, E15 1DA')
on conflict (name) do nothing;
