create table profiles (
  id uuid primary key references auth.users on delete cascade,
  preferred_language text not null default 'hi',
  created_at timestamptz default now()
);

create type complaint_status as enum ('draft','filed','in_progress','overdue','appealed','resolved','closed');
create type urgency_level as enum ('low','medium','high','emergency');

create table complaints (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  reference_id text unique not null,
  raw_transcript text not null,
  language text not null,
  category text not null,
  sub_issue text,
  location_text text,
  lat double precision,
  lng double precision,
  since_when text,
  urgency urgency_level not null default 'medium',
  department text not null,
  portal text not null check (portal in ('municipal','state','CPGRAMS')),
  portal_url text,
  formal_complaint_en text not null,
  formal_complaint_local text not null,
  photo_url text,
  status complaint_status not null default 'filed',
  created_at timestamptz default now(),
  due_at timestamptz default now() + interval '21 days'
);

create table complaint_events (
  id uuid primary key default gen_random_uuid(),
  complaint_id uuid not null references complaints on delete cascade,
  type text not null,
  status complaint_status,
  body text,
  created_at timestamptz default now()
);

create table routing_rules (
  category text primary key,
  department text not null,
  portal text not null,
  portal_url text not null,
  sla_days int not null default 21
);

alter table profiles enable row level security;
create policy "own profile" on profiles
  for all using (auth.uid() = id) with check (auth.uid() = id);

alter table complaints enable row level security;
create policy "own complaints" on complaints
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

alter table complaint_events enable row level security;
create policy "own events" on complaint_events
  for all using (
    exists (select 1 from complaints c where c.id = complaint_id and c.user_id = auth.uid())
  ) with check (
    exists (select 1 from complaints c where c.id = complaint_id and c.user_id = auth.uid())
  );

alter table routing_rules enable row level security;
create policy "read routing" on routing_rules for select using (true);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id) values (new.id) on conflict (id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

create or replace function public.mark_overdue(p_now timestamptz default now())
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  marked integer := 0;
begin
  with updated as (
    update complaints
    set status = 'overdue'
    where status in ('filed', 'in_progress') and due_at <= p_now
    returning id
  ),
  logged as (
    insert into complaint_events (complaint_id, type, status, body)
    select id, 'status_change', 'overdue', 'Marked overdue'
    from updated
    returning 1
  )
  select count(*) into marked from logged;
  return marked;
end;
$$;

revoke all on function public.mark_overdue(timestamptz) from public;
grant execute on function public.mark_overdue(timestamptz) to service_role;

insert into routing_rules (category, department, portal, portal_url) values
  ('water_supply', 'Municipal water department', 'municipal', 'https://pgportal.gov.in/'),
  ('sanitation', 'Municipal sanitation department', 'municipal', 'https://pgportal.gov.in/'),
  ('roads', 'Municipal roads department', 'municipal', 'https://pgportal.gov.in/'),
  ('streetlights', 'Municipal street lighting', 'municipal', 'https://pgportal.gov.in/'),
  ('drainage', 'Municipal drainage department', 'municipal', 'https://pgportal.gov.in/'),
  ('electricity', 'State electricity department', 'state', 'https://pgportal.gov.in/'),
  ('ration', 'Food and Civil Supplies', 'state', 'https://pgportal.gov.in/'),
  ('aadhaar', 'UIDAI', 'CPGRAMS', 'https://pgportal.gov.in/'),
  ('pension', 'Social welfare department', 'state', 'https://pgportal.gov.in/'),
  ('police', 'Local police (non-emergency)', 'state', 'https://pgportal.gov.in/'),
  ('other', 'Public grievance portal', 'CPGRAMS', 'https://pgportal.gov.in/')
on conflict (category) do nothing;

insert into storage.buckets (id, name, public)
values ('voice-notes', 'voice-notes', false), ('complaint-photos', 'complaint-photos', false)
on conflict (id) do nothing;
