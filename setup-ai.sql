-- Caller Log – AI mail body feature. Run ONCE in Supabase: SQL Editor → New query → paste → Run.
-- Safe for the current app: it only adds things, nothing is changed or removed.

-- 1. New column for the generated e-mail text
alter table public.calls add column if not exists mail_body text not null default '';

-- 2. Name used to sign the e-mails (per team member)
alter table public.team_members add column if not exists display_name text;

create or replace function public.my_display_name() returns text
language sql stable security definer set search_path = public as $$
  select display_name from public.team_members
  where lower(email) = lower(auth.jwt() ->> 'email');
$$;

-- 3. Fill in the names (replace with your real e-mails and names):
update public.team_members set display_name = 'First Lastname'  where email = 'first.person@example.com';
update public.team_members set display_name = 'Second Lastname' where email = 'second.person@example.com';
