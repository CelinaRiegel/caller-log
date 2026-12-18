# Caller Log

A web app for logging phone calls as a team. The page is hosted on GitHub Pages; the data lives in a
Supabase database, so several people can work in it at the same time and see each other's entries live.

Live: https://celinariegel.github.io/caller-log/

## Using it

- Sign in with the e-mail and password you were given.
- **+ New row** adds a call. Everything is saved automatically and shows up for the whole team.
- **Green** number = this caller has called before; their earlier info appears in **Notes**
  (`+44 …`, `44…`, `0…` and numbers without country code are matched).
- **Orange** number = the same number has called more than once on the same day.
- **Status** colours the whole cell. `resi` and `admin` fill an empty Notes field with their standard text.
- **Date** defaults to today (UK time). Change it to move a call to another day; use ‹ › or the date field
  at the top to look at other days.
- **Calls per day** chart: today and the 5 days before (Sundays skipped), all team members.
- **Export CSV** downloads everything (columns `Date, Caller, Info, Text, Status, Notes`), e.g. for Excel or backups.
- **Import CSV** adds calls from an old CSV once (it warns if calls were imported before).
- Deleting a row can be undone for a few seconds.
- **📍 Find place** (resi calls, under Info): search London streets, buildings and shopping centres –
  typos are fine. The pick is inserted where the cursor is in Info. A missing place can be added for the
  whole team. Street and building data © OpenStreetMap contributors (ODbL), set up with `setup-places.sql`.
- **🏢 Find office** (resi calls, under Mail To): fills in the JLL office nearest to the place in Info. This is a
  suggestion (right for 52 of 58 listings checked); if two offices are about equally close, you choose. Copying
  "JLL - Canary Wharf" from a listing and pasting it into Mail To picks that office for certain. Offices come from
  `setup-offices.sql`; add their e-mail addresses in Supabase → Table Editor → `offices`.
- **Open JLL** (optional): JLL's own rental search around the place, in a small window.
- To locate a place, only its name or postcode is sent to photon.komoot.io and postcodes.io, nothing about the caller.

## Managing the team (Supabase dashboard)

Two things are needed for each person:

1. **Authentication → Users → Add user → Create new user**: e-mail + password, tick *Auto Confirm User*.
2. **SQL Editor**: `insert into public.team_members (email) values ('name@company.com');`

Someone who has an account but is not in `team_members` can sign in but sees no data.
To remove someone: delete the user under Authentication → Users and
`delete from public.team_members where email = 'name@company.com';`

## Setup (once)

1. Create a Supabase project (region: London).
2. Run [`setup.sql`](setup.sql) in the SQL Editor (put the team e-mails at the bottom first).
3. Authentication → Sign In / Providers: turn **off** "Allow new users to sign up".
4. Put the Project URL and the public *anon / publishable* key into `index.html` (`SUPABASE_URL`, `SUPABASE_KEY`).
   Never put the *service_role / secret* key in here.

⚠️ Never commit CSV or Excel files with caller data – this repository is public (`.gitignore` blocks them).
