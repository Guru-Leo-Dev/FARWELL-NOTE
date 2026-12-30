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
