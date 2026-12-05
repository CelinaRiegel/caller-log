# Caller Log

A simple web app (a single `index.html`) for logging phone calls.

## Publish on GitHub Pages

1. Create a new repository on github.com, e.g. `caller-log`.
2. Upload `index.html` ("Add file → Upload files").
3. **Settings → Pages → Source: "Deploy from a branch", branch `main`, folder `/ (root)`** → Save.
4. After about a minute the app is live at `https://<your-username>.github.io/caller-log/`.

⚠️ **Do NOT upload the caller CSV to the repository.** GitHub Pages is public, so the phone
numbers would be visible to anyone. Keep the CSV on your computer and open it in the app.

## Usage

- **Open CSV**: pick your existing caller CSV. In Chrome/Edge the app remembers the file
  (on the next visit you may have to click "Reconnect file" once).
- Type a number → if it is already in the CSV the field turns **green** and the earlier info shows up in **Notes**.
  `+49 171 …`, `0049171…` and `0171/…` are recognised as the same number.
- **Orange** number = the same number has called more than once on the same day.
- **Status** colours the whole cell (admin, resi, kato, checked, zendesk, problem, done).
  `resi` and `admin` fill an empty Notes field with their standard text.
- "Today" is always the **UK date** (Europe/London), whatever the computer's time zone.
- The **Calls per day** chart shows today and the 5 days before (Sundays skipped).
- Deleting a row can be undone for a few seconds ("Undo").
- **Date** defaults to today but can be changed, e.g. to move a call to tomorrow. Rows dated in the
  future stay in the table and are only saved to the CSV once their day has come.
- Everything is saved automatically in the browser (also when the tab is closed).
- **End of day → CSV**: appends all entries up to today to the CSV.
  - Chrome/Edge: written directly into the opened file.
  - Safari/Firefox: an updated CSV is downloaded – replace your old file with it.

CSV columns are matched by their header (`Caller Number`/`Number`/`Phone`, `Info`, `Notes`, `Date` …).
`;` and `,` separators are detected automatically. Dates are written as `DD.MM.YYYY`.
