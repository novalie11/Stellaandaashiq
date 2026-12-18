-- Stella & Aashiq gallery: run this once in Supabase (SQL Editor → New query → paste → Run).
-- Guests are signed in anonymously by the page, so they need no account.
-- Everyone can see everything; each guest can only add as themselves and delete their own things.

-- 1. Storage bucket for photos and videos (public to view, 50 MB per file)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('gallery', 'gallery', true, 52428800,
        array['image/jpeg','image/png','image/webp','image/gif','video/mp4','video/webm','video/quicktime'])
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

create policy "gallery: anyone can view files"
  on storage.objects for select to anon, authenticated
  using (bucket_id = 'gallery');

create policy "gallery: guests upload into their own folder"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'gallery' and (storage.foldername(name))[1] = (select auth.uid()::text));

create policy "gallery: guests delete their own files"
  on storage.objects for delete to authenticated
  using (bucket_id = 'gallery' and (storage.foldername(name))[1] = (select auth.uid()::text));

-- 2. Photos and videos
create table if not exists public.media (
  id          uuid primary key default gen_random_uuid(),
  path        text not null unique,
  kind        text not null check (kind in ('image','video')),
  type        text,
  name        text check (char_length(name) <= 120),
  size        bigint,
  w           int,
  h           int,
  caption     text check (char_length(caption) <= 140),
  credit      text check (char_length(credit) <= 60),
  owner       uuid not null default auth.uid(),
  created_at  timestamptz not null default now()
);
alter table public.media enable row level security;

create policy "media: anyone can view"
  on public.media for select to anon, authenticated using (true);
create policy "media: guests add their own"
  on public.media for insert to authenticated
  with check (owner = (select auth.uid()) and path like (select auth.uid()::text) || '/%');
create policy "media: guests delete their own"
  on public.media for delete to authenticated
  using (owner = (select auth.uid()));

-- 3. Guestbook
create table if not exists public.guestbook (
  id          uuid primary key default gen_random_uuid(),
  name        text check (char_length(name) <= 60),
  text        text not null check (char_length(text) between 1 and 800),
  owner       uuid not null default auth.uid(),
  created_at  timestamptz not null default now()
);
alter table public.guestbook enable row level security;

create policy "guestbook: anyone can read"
  on public.guestbook for select to anon, authenticated using (true);
create policy "guestbook: guests write as themselves"
  on public.guestbook for insert to authenticated
  with check (owner = (select auth.uid()));
create policy "guestbook: guests delete their own"
  on public.guestbook for delete to authenticated
  using (owner = (select auth.uid()));

grant select on public.media, public.guestbook to anon, authenticated;
grant insert, delete on public.media, public.guestbook to authenticated;

-- 4. Live updates, so new photos and messages appear without reloading
alter publication supabase_realtime add table public.media, public.guestbook;
