-- Darjeeling Trip Splitter: secure per-user cloud storage
-- Run this entire file in Supabase Dashboard -> SQL Editor -> New query.

create table if not exists public.trip_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.trip_data enable row level security;

-- Remove broad access. Only authenticated users receive table privileges.
revoke all on table public.trip_data from anon, public;
grant select, insert, update, delete on table public.trip_data to authenticated;

-- One RLS policy ensures a signed-in user can only access their own row.
drop policy if exists "Users can manage only their own trip data" on public.trip_data;
create policy "Users can manage only their own trip data"
on public.trip_data
for all
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

-- Keep updated_at accurate even if a client omits it.
create or replace function public.set_trip_data_updated_at()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists set_trip_data_updated_at on public.trip_data;
create trigger set_trip_data_updated_at
before update on public.trip_data
for each row
execute function public.set_trip_data_updated_at();

-- Enable Realtime UPDATE events for the user's other signed-in devices.
do $$
begin
  if exists (
    select 1 from pg_publication where pubname = 'supabase_realtime'
  ) and not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'trip_data'
  ) then
    alter publication supabase_realtime add table public.trip_data;
  end if;
end;
$$;

comment on table public.trip_data is
  'One JSON snapshot per authenticated Darjeeling Trip Splitter user. RLS restricts each user to their own row.';
