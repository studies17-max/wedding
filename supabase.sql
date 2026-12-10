-- Run this in Supabase → SQL Editor
create table if not exists guests (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  phone text,
  rsvp_status text check (rsvp_status in ('attending','not_attending','maybe')),
  guest_count int default 1,
  message text,
  user_agent text,
  created_at timestamptz default now()
);
alter table guests enable row level security;
-- Guests can add themselves and update their own row (by its secret random id)
create policy "anon insert" on guests for insert to anon with check (true);
create policy "anon update" on guests for update to anon using (true) with check (true);
-- Nobody reads the list from the website; view guests in the Supabase Table Editor

-- ===== ADMIN ACCESS =====
-- Only these admin emails can read the guest list from admin.html.
-- Replace with your own email(s), then create the user in Supabase → Authentication → Users → Add user.
create policy "admin read" on guests for select to authenticated
  using ((auth.jwt() ->> 'email') in ('you@example.com', 'partner@example.com'));
