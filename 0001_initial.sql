-- Hauskreis 24 initial schema
-- Run in Supabase SQL Editor. Uses auth.users as identity provider.

create extension if not exists pgcrypto;

create type public.membership_role as enum ('resident', 'house_representative', 'manager');
create type public.membership_status as enum ('pending', 'active', 'ended', 'rejected');
create type public.scope_type as enum ('building', 'neighborhood');
create type public.post_visibility as enum ('members', 'public');
create type public.subscription_status as enum ('trialing', 'active', 'past_due', 'canceled', 'incomplete');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null check (char_length(display_name) between 1 and 80),
  avatar_url text,
  bio text check (bio is null or char_length(bio) <= 500),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.organizations (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 2 and 160),
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now()
);

create table public.organization_members (
  organization_id uuid not null references public.organizations(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('owner','admin','staff')),
  created_at timestamptz not null default now(),
  primary key (organization_id, user_id)
);

create table public.buildings (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid references public.organizations(id) on delete set null,
  name text not null,
  address_line text not null,
  postal_code text not null,
  city text not null,
  country_code char(2) not null default 'DE',
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now()
);

create table public.units (
  id uuid primary key default gen_random_uuid(),
  building_id uuid not null references public.buildings(id) on delete cascade,
  label text not null,
  created_at timestamptz not null default now(),
  unique(building_id, label)
);

create table public.building_memberships (
  id uuid primary key default gen_random_uuid(),
  building_id uuid not null references public.buildings(id) on delete cascade,
  unit_id uuid references public.units(id) on delete set null,
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.membership_role not null default 'resident',
  status public.membership_status not null default 'pending',
  starts_at date,
  ends_at date,
  created_at timestamptz not null default now(),
  unique(building_id, user_id),
  check (ends_at is null or starts_at is null or ends_at >= starts_at)
);

create table public.neighborhoods (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  city text not null,
  postal_code text,
  description text check (description is null or char_length(description) <= 1000),
  is_public boolean not null default true,
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now()
);

create table public.neighborhood_memberships (
  neighborhood_id uuid not null references public.neighborhoods(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key (neighborhood_id, user_id)
);

create table public.posts (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references auth.users(id) on delete cascade,
  scope public.scope_type not null,
  building_id uuid references public.buildings(id) on delete cascade,
  neighborhood_id uuid references public.neighborhoods(id) on delete cascade,
  visibility public.post_visibility not null default 'members',
  body text not null check (char_length(body) between 1 and 5000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (
    (scope = 'building' and building_id is not null and neighborhood_id is null and visibility = 'members')
    or
    (scope = 'neighborhood' and neighborhood_id is not null and building_id is null)
  )
);

create table public.comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.posts(id) on delete cascade,
  author_id uuid not null references auth.users(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 2000),
  created_at timestamptz not null default now()
);

create table public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  organization_id uuid references public.organizations(id) on delete cascade,
  plan_key text not null check (plan_key in ('free','resident_plus','manager_pro')),
  status public.subscription_status not null default 'incomplete',
  provider text,
  provider_customer_id text,
  provider_subscription_id text unique,
  current_period_end timestamptz,
  created_at timestamptz not null default now(),
  check ((user_id is not null)::int + (organization_id is not null)::int = 1)
);

create index posts_building_created_idx on public.posts(building_id, created_at desc);
create index posts_neighborhood_created_idx on public.posts(neighborhood_id, created_at desc);
create index comments_post_created_idx on public.comments(post_id, created_at);
create index memberships_user_status_idx on public.building_memberships(user_id, status);
create index neighborhoods_city_idx on public.neighborhoods(city);

-- Security helper functions. SECURITY DEFINER functions have fixed search_path.
create or replace function public.is_active_building_member(target_building uuid)
returns boolean language sql stable security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1 from public.building_memberships bm
    where bm.building_id = target_building
      and bm.user_id = auth.uid()
      and bm.status = 'active'
      and (bm.ends_at is null or bm.ends_at >= current_date)
  );
$$;

create or replace function public.is_org_member(target_org uuid)
returns boolean language sql stable security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1 from public.organization_members om
    where om.organization_id = target_org and om.user_id = auth.uid()
  );
$$;

create or replace function public.is_neighborhood_member(target_neighborhood uuid)
returns boolean language sql stable security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1 from public.neighborhood_memberships nm
    where nm.neighborhood_id = target_neighborhood and nm.user_id = auth.uid()
  );
$$;


-- Automatically make the organization creator its initial owner and
-- the neighborhood creator its first member.
create or replace function public.add_organization_creator()
returns trigger language plpgsql security definer
set search_path = public, pg_temp
as $$
begin
  insert into public.organization_members (organization_id, user_id, role)
  values (new.id, new.created_by, 'owner')
  on conflict do nothing;
  return new;
end;
$$;
create trigger organization_creator_membership
after insert on public.organizations
for each row execute procedure public.add_organization_creator();

create or replace function public.add_neighborhood_creator()
returns trigger language plpgsql security definer
set search_path = public, pg_temp
as $$
begin
  insert into public.neighborhood_memberships (neighborhood_id, user_id)
  values (new.id, new.created_by)
  on conflict do nothing;
  return new;
end;
$$;
create trigger neighborhood_creator_membership
after insert on public.neighborhoods
for each row execute procedure public.add_neighborhood_creator();

alter table public.profiles enable row level security;
alter table public.organizations enable row level security;
alter table public.organization_members enable row level security;
alter table public.buildings enable row level security;
alter table public.units enable row level security;
alter table public.building_memberships enable row level security;
alter table public.neighborhoods enable row level security;
alter table public.neighborhood_memberships enable row level security;
alter table public.posts enable row level security;
alter table public.comments enable row level security;
alter table public.subscriptions enable row level security;

-- Profiles: users can read their own profile and profiles of users sharing a building.
create policy "profile_select_self_or_housemate" on public.profiles for select to authenticated
using (
  id = auth.uid()
  or exists (
    select 1 from public.building_memberships mine
    join public.building_memberships theirs on theirs.building_id = mine.building_id
    where mine.user_id = auth.uid() and mine.status = 'active'
      and theirs.user_id = profiles.id and theirs.status = 'active'
  )
  or exists (
    select 1 from public.neighborhood_memberships nm
    where nm.user_id = profiles.id
      and exists (select 1 from public.neighborhood_memberships mine
                  where mine.neighborhood_id = nm.neighborhood_id and mine.user_id = auth.uid())
  )
);
create policy "profile_insert_self" on public.profiles for insert to authenticated
with check (id = auth.uid());
create policy "profile_update_self" on public.profiles for update to authenticated
using (id = auth.uid()) with check (id = auth.uid());

create policy "org_select_members" on public.organizations for select to authenticated
using (public.is_org_member(id));
create policy "org_insert_creator" on public.organizations for insert to authenticated
with check (created_by = auth.uid());
create policy "org_update_admin" on public.organizations for update to authenticated
using (exists(select 1 from public.organization_members om where om.organization_id=id and om.user_id=auth.uid() and om.role in ('owner','admin')))
with check (exists(select 1 from public.organization_members om where om.organization_id=id and om.user_id=auth.uid() and om.role in ('owner','admin')));

create policy "org_members_select_same_org" on public.organization_members for select to authenticated
using (user_id = auth.uid() or public.is_org_member(organization_id));
create policy "org_members_insert_owner_only" on public.organization_members for insert to authenticated
with check (
  (user_id = auth.uid() and role = 'owner' and exists(
    select 1 from public.organizations o where o.id = organization_id and o.created_by = auth.uid()
  ))
  or exists(select 1 from public.organization_members om where om.organization_id=organization_id and om.user_id=auth.uid() and om.role in ('owner','admin'))
);

create policy "buildings_select_members_or_managers" on public.buildings for select to authenticated
using (public.is_active_building_member(id) or (organization_id is not null and public.is_org_member(organization_id)));
create policy "buildings_insert_creator" on public.buildings for insert to authenticated
with check (created_by = auth.uid() and (organization_id is null or public.is_org_member(organization_id)));
create policy "buildings_update_managers" on public.buildings for update to authenticated
using (organization_id is not null and public.is_org_member(organization_id))
with check (organization_id is not null and public.is_org_member(organization_id));

create policy "units_select_building_members" on public.units for select to authenticated
using (public.is_active_building_member(building_id) or exists(select 1 from public.buildings b where b.id=building_id and b.organization_id is not null and public.is_org_member(b.organization_id)));

create policy "building_memberships_select_self_house_or_manager" on public.building_memberships for select to authenticated
using (user_id = auth.uid() or public.is_active_building_member(building_id) or exists(select 1 from public.buildings b where b.id=building_id and b.organization_id is not null and public.is_org_member(b.organization_id)));
create policy "building_memberships_insert_self_pending" on public.building_memberships for insert to authenticated
with check (user_id = auth.uid() and status = 'pending');
create policy "building_memberships_update_manager" on public.building_memberships for update to authenticated
using (exists(select 1 from public.buildings b where b.id=building_id and b.organization_id is not null and public.is_org_member(b.organization_id)))
with check (exists(select 1 from public.buildings b where b.id=building_id and b.organization_id is not null and public.is_org_member(b.organization_id)));

create policy "neighborhoods_select_public_or_member" on public.neighborhoods for select to authenticated
using (is_public or public.is_neighborhood_member(id));
create policy "neighborhoods_insert_creator" on public.neighborhoods for insert to authenticated
with check (created_by = auth.uid());
create policy "neighborhoods_update_creator" on public.neighborhoods for update to authenticated
using (created_by = auth.uid()) with check (created_by = auth.uid());

create policy "neighborhood_members_select_members" on public.neighborhood_memberships for select to authenticated
using (user_id = auth.uid() or public.is_neighborhood_member(neighborhood_id));
create policy "neighborhood_members_insert_self" on public.neighborhood_memberships for insert to authenticated
with check (user_id = auth.uid() and exists(select 1 from public.neighborhoods n where n.id=neighborhood_id and n.is_public));

create policy "posts_select_scope" on public.posts for select to authenticated
using (
  (scope = 'building' and public.is_active_building_member(building_id))
  or
  (scope = 'neighborhood' and exists(select 1 from public.neighborhoods n where n.id=neighborhood_id and n.is_public))
);
create policy "posts_insert_scope_member" on public.posts for insert to authenticated
with check (
  author_id = auth.uid()
  and (
    (scope = 'building' and public.is_active_building_member(building_id))
    or
    (scope = 'neighborhood' and public.is_neighborhood_member(neighborhood_id))
  )
);
create policy "posts_update_author" on public.posts for update to authenticated
using (author_id = auth.uid()) with check (author_id = auth.uid());
create policy "posts_delete_author" on public.posts for delete to authenticated
using (author_id = auth.uid());

create policy "comments_select_visible_post" on public.comments for select to authenticated
using (exists(select 1 from public.posts p where p.id=post_id));
create policy "comments_insert_visible_post" on public.comments for insert to authenticated
with check (author_id = auth.uid() and exists(select 1 from public.posts p where p.id=post_id));
create policy "comments_delete_author" on public.comments for delete to authenticated
using (author_id = auth.uid());

-- Users can only see their own subscription rows. Subscription writes must be performed
-- by a trusted server/webhook, not directly by clients.
create policy "subscriptions_select_owner" on public.subscriptions for select to authenticated
using (user_id = auth.uid() or (organization_id is not null and public.is_org_member(organization_id)));

-- Do not grant anon access to application tables.
revoke all on all tables in schema public from anon;
grant select, insert, update, delete on public.profiles, public.posts, public.comments,
  public.neighborhood_memberships, public.building_memberships to authenticated;
grant select, insert, update on public.organizations, public.organization_members,
  public.buildings, public.units, public.neighborhoods to authenticated;
grant select on public.subscriptions to authenticated;

-- Trigger: create a minimal profile after Supabase Auth signup.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer
set search_path = public, pg_temp
as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data->>'display_name', split_part(new.email, '@', 1)))
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();
