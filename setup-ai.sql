-- Caller Log – AI mail body feature. Run ONCE in Supabase: SQL Editor → New query → paste → Run.
-- Safe for the current app: it only adds a column, nothing is changed or removed.

-- New column for the generated e-mail text
alter table public.calls add column if not exists mail_body text not null default '';
