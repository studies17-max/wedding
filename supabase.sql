-- ============================================================
-- Wedding website — run ALL of this in Supabase → SQL Editor
-- 1) Replace the admin email(s) in is_admin() below first.
-- ============================================================

-- ===== WHO IS ADMIN (edit emails here only) =====
create or replace function is_admin() returns boolean
language sql stable as $$
  select coalesce(auth.jwt() ->> 'email', '') in ('interlacestudies17@gmail.com')
$$;

-- ===== GUESTS =====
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
drop policy if exists "anon insert" on guests;
drop policy if exists "anon update" on guests;
drop policy if exists "admin read" on guests;
drop policy if exists "admin delete" on guests;
create policy "anon insert" on guests for insert to anon with check (true);
create policy "anon update" on guests for update to anon using (true) with check (true);
create policy "admin read" on guests for select to authenticated using (is_admin());
create policy "admin delete" on guests for delete to authenticated using (is_admin());

-- ===== WEBSITE CONTENT (edited from admin.html) =====
create table if not exists site_content (
  id int primary key default 1 check (id = 1),
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz default now()
);
insert into site_content (id, data) values (1, '{}'::jsonb) on conflict (id) do nothing;
alter table site_content enable row level security;
drop policy if exists "public read content" on site_content;
drop policy if exists "admin update content" on site_content;
create policy "public read content" on site_content for select to anon, authenticated using (true);
create policy "admin update content" on site_content for update to authenticated using (is_admin()) with check (is_admin());

-- ===== PERMISSIONS =====
grant usage on schema public to anon, authenticated;
grant insert, update on table guests to anon;
grant select, delete on table guests to authenticated;
grant select on table site_content to anon, authenticated;
grant update on table site_content to authenticated;

-- ===== PHOTO STORAGE =====
insert into storage.buckets (id, name, public) values ('photos', 'photos', true)
  on conflict (id) do update set public = true;
drop policy if exists "admin upload photos" on storage.objects;
drop policy if exists "admin delete photos" on storage.objects;
create policy "admin upload photos" on storage.objects for insert to authenticated
  with check (bucket_id = 'photos' and is_admin());
create policy "admin delete photos" on storage.objects for delete to authenticated
  using (bucket_id = 'photos' and is_admin());
