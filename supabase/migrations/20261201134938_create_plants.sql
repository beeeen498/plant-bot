create table public.plants (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name       text not null,
  variety    text,
  location_type text not null check (location_type in ('ground', 'raised_bed', 'pot')),
  gets_rain  boolean not null,
  planted_on date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index plants_user_id_idx on public.plants (user_id);

alter table public.plants enable row level security;

create policy "Users can view their own plants"
on public.plants for select
to authenticated
using ((select auth.uid()) = user_id);

create policy "Users can add their own plants"
on public.plants for insert
to authenticated
with check ((select auth.uid()) = user_id);

create policy "Users can edit their own plants"
on public.plants for update
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create policy "Users can delete their own plants"
on public.plants for delete
to authenticated
using ((select auth.uid()) = user_id);

create function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger plants_set_updated_at
before update on public.plants
for each row
execute function public.set_updated_at();
