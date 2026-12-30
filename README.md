# Farewell note page

A flip-card page where colleagues can leave a note, anonymously or with their name.

## Files

| File | Purpose |
|---|---|
| `index.html` | The page (fonts are built in) |
| `manifest.webmanifest` | Lets people add the page to their home screen |
| `icons/` | Favicon and app icons |
| `supabase-setup.sql` | Creates the database table |

## Set up Supabase

### 1. Open your project
Sign in at https://supabase.com/dashboard and open your existing project (a new one works too).

### 2. Create the table
Open **SQL Editor**, start a new query, paste all of this and click **Run**.

```sql
-- Safe to run in an existing project: it only creates and configures farewell_notes
create table public.farewell_notes (
  id      uuid primary key default gen_random_uuid(),
  message text not null check (char_length(message) between 2 and 2000),
  name    text check (char_length(name) <= 60),
  sent_on date not null default current_date
);

alter table public.farewell_notes enable row level security;
revoke all on public.farewell_notes from anon, authenticated;

-- Visitors (public key): add a note only
grant usage on schema public to anon;
grant insert (message, name) on public.farewell_notes to anon;
create policy "anyone can leave a farewell note" on public.farewell_notes
  for insert to anon with check (true);

-- You, from a trusted backend (secret key): full access
grant select, insert, update, delete on public.farewell_notes to service_role;
```

Do not grant `select`, `update` or `delete` to `anon`: the public key is visible in the page.

### 3. Copy the URL and key
1. Click **Connect** at the top of the project. It shows the **Project URL** and **publishable key**.
2. The keys are also under **Settings > API Keys**. If there is no publishable key, create one there.
3. The publishable key starts with `sb_publishable_`. **Never** use a secret or `service_role` key in the page.

### 4. Add them to the page
Open `index.html`, search for `SUPABASE_URL`, and fill both lines:

```js
const SUPABASE_URL = "https://YOUR-PROJECT-REF.supabase.co";
const SUPABASE_KEY = "sb_publishable_...";
```

The preview banner disappears once both are filled.

## Publish

1. Upload everything, keeping the same folder structure, to a folder such as `note/` on your hosting.
2. Share the address **with the trailing slash**, for example `https://www.guruleo.com/note/`.
   Without it, some hosts fail to find the icons and manifest.
3. The page must be served over `https`.

## Test before sending
- [ ] Send an anonymous note from your phone.
- [ ] Send a note with a name from a laptop.
- [ ] Check both in **Table Editor > farewell_notes**.
- [ ] Open the link in a private window and check the icon in the tab.
- [ ] On the phone, use **Add to Home screen** and check the icon.

## Good to know
- **Reading notes:** Table Editor > `farewell_notes`. Visitors can only add notes, not read them.
- **Privacy:** the table has no IP address and only the date. Supabase's system logs do record IPs for a while, so don't use them to identify senders.
- **Free plan:** projects can be paused after about a week without activity. Check the dashboard while the link is in use, and restore the project if it is paused.
- **Spam:** the page has a hidden trap field, but it won't stop someone who calls the database directly. If junk appears, delete those rows or remove the insert policy to stop new notes.
- **Offline:** the manifest adds the home-screen icon; sending a note still needs internet.
