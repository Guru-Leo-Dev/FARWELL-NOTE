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
