-- Hauskreis 24: platform modules + premium entitlements
-- Apply after 0001_initial.sql.

create type public.billing_interval as enum ('month','year');
create type public.ticket_status as enum ('open','in_progress','waiting','resolved','closed');
create type public.ticket_priority as enum ('low','normal','high','urgent');

create table public.conversations (
  id uuid primary key default gen_random_uuid(),
  building_id uuid references public.buildings(id) on delete cascade,
  neighborhood_id uuid references public.neighborhoods(id) on delete cascade,
  is_group boolean not null default false,
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now(),
  check (
    (building_id is not null and neighborhood_id is null)
    or (building_id is null and neighborhood_id is not null)
  )
);

create table public.conversation_members (
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key (conversation_id,user_id)
);

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  sender_id uuid not null references auth.users(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 5000),
  created_at timestamptz not null default now(),
  edited_at timestamptz
);

create table public.events (
  id uuid primary key default gen_random_uuid(),
  building_id uuid references public.buildings(id) on delete cascade,
  neighborhood_id uuid references public.neighborhoods(id) on delete cascade,
  created_by uuid not null references auth.users(id),
  title text not null check (char_length(title) between 2 and 160),
  description text check (description is null or char_length(description) <= 3000),
  starts_at timestamptz not null,
  ends_at timestamptz,
  created_at timestamptz not null default now(),
  check ((building_id is not null)::int + (neighborhood_id is not null)::int = 1),
  check (ends_at is null or ends_at > starts_at)
);

create table public.event_participants (
  event_id uuid not null references public.events(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  response text not null default 'going' check (response in ('going','maybe','not_going')),
  created_at timestamptz not null default now(),
  primary key (event_id,user_id)
);

create table public.maintenance_tickets (
  id uuid primary key default gen_random_uuid(),
  building_id uuid not null references public.buildings(id) on delete cascade,
  created_by uuid not null references auth.users(id),
  assigned_to uuid references auth.users(id),
  title text not null check (char_length(title) between 3 and 160),
  description text not null check (char_length(description) between 5 and 5000),
  status public.ticket_status not null default 'open',
  priority public.ticket_priority not null default 'normal',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.listings (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references auth.users(id) on delete cascade,
  neighborhood_id uuid not null references public.neighborhoods(id) on delete cascade,
  title text not null check (char_length(title) between 3 and 120),
  description text check (description is null or char_length(description) <= 2000),
  listing_type text not null check (listing_type in ('giveaway','exchange','sale','request')),
  price_cents integer check (price_cents is null or price_cents >= 0),
  status text not null default 'active' check (status in ('active','reserved','completed','removed')),
  created_at timestamptz not null default now()
);

create table public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references auth.users(id),
  target_type text not null check (target_type in ('post','comment','profile','listing','message')),
  target_id uuid not null,
  reason text not null check (char_length(reason) between 3 and 1000),
  status text not null default 'open' check (status in ('open','reviewing','resolved','dismissed')),
  created_at timestamptz not null default now()
);

create table public.feature_entitlements (
  plan_key text not null,
  feature_key text not null,
  enabled boolean not null default true,
  limit_value integer,
  primary key (plan_key,feature_key)
);

insert into public.feature_entitlements(plan_key,feature_key,enabled,limit_value) values
('free','community_feed',true,null),
('free','basic_chat',true,null),
('free','events',true,10),
('free','ai_questions_monthly',true,5),
('free','saved_items',true,10),
('free','advanced_search',false,0),
('free','advanced_analytics',false,0),
('resident_plus','community_feed',true,null),
('resident_plus','basic_chat',true,null),
('resident_plus','events',true,null),
('resident_plus','ai_questions_monthly',true,200),
('resident_plus','saved_items',true,null),
('resident_plus','advanced_search',true,null),
('resident_plus','advanced_analytics',true,null),
('manager_pro','property_management',true,null),
('manager_pro','maintenance_management',true,null),
('manager_pro','team_roles',true,null),
('manager_pro','advanced_analytics',true,null)
on conflict (plan_key,feature_key) do nothing;

create table public.subscription_events (
  id uuid primary key default gen_random_uuid(),
  provider text not null,
  provider_event_id text not null unique,
  event_type text not null,
  processed_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.audit_logs (
  id bigint generated always as identity primary key,
  actor_id uuid references auth.users(id),
  organization_id uuid references public.organizations(id),
  action text not null,
  entity_type text not null,
  entity_id uuid,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index messages_conversation_created_idx on public.messages(conversation_id,created_at desc);
create index events_building_starts_idx on public.events(building_id,starts_at);
create index events_neighborhood_starts_idx on public.events(neighborhood_id,starts_at);
create index tickets_building_status_idx on public.maintenance_tickets(building_id,status,created_at desc);
create index listings_neighborhood_status_idx on public.listings(neighborhood_id,status,created_at desc);

alter table public.conversations enable row level security;
alter table public.conversation_members enable row level security;
alter table public.messages enable row level security;
alter table public.events enable row level security;
alter table public.event_participants enable row level security;
alter table public.maintenance_tickets enable row level security;
alter table public.listings enable row level security;
alter table public.reports enable row level security;
alter table public.feature_entitlements enable row level security;
alter table public.subscription_events enable row level security;
alter table public.audit_logs enable row level security;

-- A conversation is visible only to its members.
create policy "conversation_members_read_conversation" on public.conversations
for select to authenticated using (
  exists(select 1 from public.conversation_members cm where cm.conversation_id=id and cm.user_id=auth.uid())
);
create policy "conversation_member_read_members" on public.conversation_members
for select to authenticated using (
  user_id=auth.uid() or exists(select 1 from public.conversation_members cm where cm.conversation_id=conversation_id and cm.user_id=auth.uid())
);
create policy "conversation_member_insert_self" on public.conversation_members
for insert to authenticated with check (
  user_id=auth.uid() and exists(
    select 1 from public.conversations c
    where c.id=conversation_id and (
      (c.building_id is not null and public.is_active_building_member(c.building_id))
      or (c.neighborhood_id is not null and public.is_neighborhood_member(c.neighborhood_id))
    )
  )
);
create policy "messages_read_members" on public.messages
for select to authenticated using (
  exists(select 1 from public.conversation_members cm where cm.conversation_id=messages.conversation_id and cm.user_id=auth.uid())
);
create policy "messages_send_as_member" on public.messages
for insert to authenticated with check (
  sender_id=auth.uid() and exists(
    select 1 from public.conversation_members cm
    where cm.conversation_id=messages.conversation_id and cm.user_id=auth.uid()
  )
);

create policy "events_read_public_or_member" on public.events
for select to authenticated using (
  (building_id is not null and public.is_active_building_member(building_id))
  or (neighborhood_id is not null and exists(select 1 from public.neighborhoods n where n.id=neighborhood_id and n.is_public))
);
create policy "events_create_as_member" on public.events
for insert to authenticated with check (
  created_by=auth.uid() and (
    (building_id is not null and public.is_active_building_member(building_id))
    or (neighborhood_id is not null and public.is_neighborhood_member(neighborhood_id))
  )
);
create policy "events_update_creator" on public.events
for update to authenticated using (created_by=auth.uid()) with check (created_by=auth.uid());

create policy "event_participants_read" on public.event_participants
for select to authenticated using (user_id=auth.uid() or exists(select 1 from public.events e where e.id=event_id));
create policy "event_participants_self_manage" on public.event_participants
for insert to authenticated with check (user_id=auth.uid() and exists(select 1 from public.events e where e.id=event_id));
create policy "event_participants_self_update" on public.event_participants
for update to authenticated using (user_id=auth.uid()) with check (user_id=auth.uid());

create policy "tickets_read_reporter_or_manager" on public.maintenance_tickets
for select to authenticated using (
  created_by=auth.uid() or exists(
    select 1 from public.buildings b
    where b.id=building_id and b.organization_id is not null and public.is_org_member(b.organization_id)
  )
);
create policy "tickets_create_active_resident" on public.maintenance_tickets
for insert to authenticated with check (created_by=auth.uid() and public.is_active_building_member(building_id));
create policy "tickets_manager_update" on public.maintenance_tickets
for update to authenticated using (exists(
  select 1 from public.buildings b where b.id=building_id
  and b.organization_id is not null and public.is_org_member(b.organization_id)
)) with check (exists(
  select 1 from public.buildings b where b.id=building_id
  and b.organization_id is not null and public.is_org_member(b.organization_id)
));

create policy "listings_read_public_neighborhood" on public.listings
for select to authenticated using (exists(
  select 1 from public.neighborhoods n where n.id=neighborhood_id and n.is_public
));
create policy "listings_create_neighborhood_member" on public.listings
for insert to authenticated with check (seller_id=auth.uid() and public.is_neighborhood_member(neighborhood_id));
create policy "listings_update_seller" on public.listings
for update to authenticated using (seller_id=auth.uid()) with check (seller_id=auth.uid());

create policy "reports_create_self" on public.reports
for insert to authenticated with check (reporter_id=auth.uid());
create policy "reports_read_own" on public.reports
for select to authenticated using (reporter_id=auth.uid());

create policy "entitlements_read_authenticated" on public.feature_entitlements
for select to authenticated using (true);
-- Subscription event and audit log writes are server-only (service role), no client policies.

grant select,insert,update on public.conversations,public.conversation_members,public.messages,
  public.events,public.event_participants,public.maintenance_tickets,public.listings,public.reports to authenticated;
grant select on public.feature_entitlements to authenticated;
revoke all on public.subscription_events,public.audit_logs from anon,authenticated;
