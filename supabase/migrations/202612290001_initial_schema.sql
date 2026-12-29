create extension if not exists pgcrypto;
create table if not exists public.places (
 id uuid primary key default gen_random_uuid(), name text not null, category text not null,
 description text not null default '', address text not null, city text not null default 'Ижевск',
 price text not null default 'Уточняйте', rating numeric(2,1) not null default 0 check(rating between 0 and 5),
 image_url text, tag text, latitude double precision, longitude double precision,
 is_published boolean not null default false, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index if not exists places_city_published_idx on public.places(city,is_published);
create index if not exists places_category_idx on public.places(category);
alter table public.places enable row level security;
drop policy if exists "Published places are readable by everyone" on public.places;
create policy "Published places are readable by everyone" on public.places for select to anon,authenticated using(is_published=true);
create table if not exists public.favorites (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 place_id uuid not null references public.places(id) on delete cascade, created_at timestamptz not null default now(), unique(user_id,place_id)
);
alter table public.favorites enable row level security;
drop policy if exists "Users manage their own favorites" on public.favorites;
create policy "Users manage their own favorites" on public.favorites for all to authenticated using(auth.uid()=user_id) with check(auth.uid()=user_id);
create table if not exists public.events (
 id uuid primary key default gen_random_uuid(), title text not null, description text not null default '', venue text not null,
 city text not null default 'Ижевск', starts_at timestamptz not null, ends_at timestamptz, price text not null default 'Уточняйте',
 image_url text, source_url text, is_published boolean not null default false, created_at timestamptz not null default now()
);
create index if not exists events_city_starts_idx on public.events(city,starts_at);
alter table public.events enable row level security;
drop policy if exists "Published events are readable by everyone" on public.events;
create policy "Published events are readable by everyone" on public.events for select to anon,authenticated using(is_published=true);