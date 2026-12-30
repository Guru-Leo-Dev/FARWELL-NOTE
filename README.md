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

### 1. Create a project
1. Go to https://supabase.com/dashboard and sign in (GitHub sign-in works).
2. Click **New project** and pick your organisation.
3. Name it `farewell-notes`, set a strong database password and save it somewhere safe.
4. Choose a region near your team (for India, Mumbai or Singapore).
5. Click **Create new project** and wait until it is ready.

### 2. Create the table
1. Open **SQL Editor** in the left sidebar and start a new query.
2. Paste all of the SQL below and click **Run**. You should see "Success".

```sql
-- Run once in Supabase: SQL Editor > New query > paste > Run
create table public.notes (
  id      uuid primary key default gen_random_uuid(),
  message text not null check (char_length(message) between 2 and 2000),
  name    text check (char_length(name) <= 60),
  sent_on date not null default current_date   -- date only, no exact time
);

-- Visitors may add a note, but can never read, edit or delete
alter table public.notes enable row level security;
revoke all on public.notes from anon, authenticated;
grant insert (message, name) on public.notes to anon;
create policy "anyone can leave a note" on public.notes
  for insert to anon with check (true);

-- Read your notes in Table Editor > notes
```

Already ran the older 1000-character version? Run only this instead:

```sql
alter table public.notes drop constraint notes_message_check;
alter table public.notes add constraint notes_message_check
  check (char_length(message) between 2 and 2000);
```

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
- [ ] Check both in **Table Editor > notes**.
- [ ] Open the link in a private window and check the icon in the tab.
- [ ] On the phone, use **Add to Home screen** and check the icon.

## Good to know
- **Reading notes:** Table Editor > `notes`. Visitors can only add notes, not read them.
- **Privacy:** the table has no IP address and only the date. Supabase's system logs do record IPs for a while, so don't use them to identify senders.
- **Free plan:** projects can be paused after about a week without activity. Check the dashboard while the link is in use, and restore the project if it is paused.
- **Spam:** the page has a hidden trap field, but it won't stop someone who calls the database directly. If junk appears, delete those rows or pause the project.
- **Offline:** the manifest adds the home-screen icon; sending a note still needs internet.
