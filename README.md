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
- Every new row starts with Name, Email and Address in **Info**. Choosing `resi`, `admin` or `kato` adds that status's
  own fields below, also if something is already written. Text is never changed; unfilled fields of another status
  disappear, and empty fields are ignored for the mail. The lists are `BASE_FIELDS` and `INFO_FIELDS` in `index.html`.
- **Date** defaults to today (UK time). Change it to move a call to another day; use ‹ › or the date field
  at the top to look at other days.
- **Calls per day** chart: today and the 5 days before (Sundays skipped), all team members.
- **Calls by time of day** chart: calls per hour (UK time, when the row was added), one line per day for the same 6 days.
  Each weekday has its own colour; today is in full colour, the others when you point at their line or legend. Imported calls and calls entered
  for or moved to another day have no real time and are not counted.
- **Export CSV** downloads everything (columns `Date, Caller, Info, Text, Status, Notes`), e.g. for Excel or backups.
- **Import CSV** adds calls from an old CSV once (it warns if calls were imported before).
- Deleting a row can be undone for a few seconds.
- **📍 Find place** (resi and admin calls, under Info): search London streets, buildings and shopping centres –
  typos are fine. The pick is inserted where the cursor is in Info. A missing place can be added for the
  whole team. Street and building data © OpenStreetMap contributors (ODbL), set up with `setup-places.sql`.
- **🏢 Office from JLL** (resi calls, under Mail To): fills in the office of the first JLL rental listing near the place
  in Info. Needs Chrome or Brave with the small extension (below). Mail To also offers the offices as a list, and
  "JLL - Canary Wharf" copied from a listing can be pasted there.
- **Open JLL** (optional): JLL's own rental search around the place, in a small window.
- To locate a place, only its name or postcode is sent to photon.komoot.io and postcodes.io, nothing about the caller.

## Extension for “Office from JLL” (Chrome or Brave, once per browser)

1. Get the folder `jll-extension` (GitHub: Code → Download ZIP, unzip) and keep it somewhere permanent.
2. Open `chrome://extensions` in Chrome or `brave://extensions` in Brave, switch on **Developer mode** (top right).
3. **Load unpacked** → choose the folder `jll-extension`, then reload the Caller Log.

It may only read `residential.jll.co.uk` and only acts on a click in the Caller Log. JLL allows automated reading of its
website only with written permission.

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
