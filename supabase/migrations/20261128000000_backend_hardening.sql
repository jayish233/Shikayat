-- Backend hardening: routing data, indexes, collision-free reference ids,
-- scoped escalation, pg_cron, storage policies, realtime.

------------------------------------------------------------------ routing
alter table routing_rules
  add column if not exists department_local jsonb not null default '{}'::jsonb,
  add column if not exists portal_name text not null default 'CPGRAMS',
  add column if not exists hints jsonb not null default '[]'::jsonb;

alter table routing_rules drop constraint if exists routing_rules_portal_check;
alter table routing_rules add constraint routing_rules_portal_check
  check (portal in ('municipal','state','CPGRAMS'));

-- Copy of assets/config/routing.json (the app's offline fallback). Keep the two in sync.
insert into routing_rules (category, department, department_local, portal, portal_url, portal_name, sla_days, hints)
select r->>'category', r->>'department', r->'department_local', r->>'portal',
       r->>'portal_url', r->>'portal_name', (r->>'sla_days')::int, r->'hints'
from jsonb_array_elements(($routing$
{"rules":[{"category":"water_supply","department":"Municipal water department","department_local":{"hi":"नगर निगम जल विभाग","en":"Municipal water department","ta":"நகராட்சி நீர் துறை","bn":"পৌর জল বিভাগ","mr":"नगरपालिका जल विभाग","te":"మున్సిపల్ నీటి విభాగం"},"portal":"municipal","portal_url":"https://pgportal.gov.in/","portal_name":"CPGRAMS","sla_days":21,"hints":[{"match":["rohini","delhi","रोहिणी","दिल्ली","new delhi"],"department":"Delhi Jal Board","department_local":{"hi":"दिल्ली जल बोर्ड","en":"Delhi Jal Board","ta":"டெல்லி ஜல் போர்டு","bn":"দিল্লি জল বোর্ড","mr":"दिल्ली जल मंडळ","te":"ఢిల్లీ జల్ బోర్డు"},"portal":"municipal","portal_url":"https://djb.gov.in/","portal_name":"DJB"}]},{"category":"sanitation","department":"Municipal sanitation department","department_local":{"hi":"स्वच्छता विभाग","en":"Municipal sanitation department","ta":"தூய்மைத் துறை","bn":"পরিচ্ছন্নতা বিভাগ","mr":"स्वच्छता विभाग","te":"పారిశుద్ధ్య విభాగం"},"portal":"municipal","portal_url":"https://pgportal.gov.in/","portal_name":"CPGRAMS","sla_days":21,"hints":[]},{"category":"roads","department":"Municipal roads department","department_local":{"hi":"सड़क विभाग","en":"Municipal roads department","ta":"சாலைத் துறை","bn":"সড়ক বিভাগ","mr":"रस्ते विभाग","te":"రోడ్ల విభాగం"},"portal":"municipal","portal_url":"https://pgportal.gov.in/","portal_name":"CPGRAMS","sla_days":21,"hints":[]},{"category":"streetlights","department":"Municipal street lighting","department_local":{"hi":"स्ट्रीटलाइट विभाग","en":"Municipal street lighting","ta":"தெருவிளக்குத் துறை","bn":"রাস্তার আলো বিভাগ","mr":"पथदिवा विभाग","te":"వీధి దీపాల విభాగం"},"portal":"municipal","portal_url":"https://pgportal.gov.in/","portal_name":"CPGRAMS","sla_days":21,"hints":[]},{"category":"drainage","department":"Municipal drainage department","department_local":{"hi":"जल निकासी विभाग","en":"Municipal drainage department","ta":"வடிகால் துறை","bn":"নিকাশি বিভাগ","mr":"नाली विभाग","te":"డ్రైనేజీ విభాగం"},"portal":"municipal","portal_url":"https://pgportal.gov.in/","portal_name":"CPGRAMS","sla_days":21,"hints":[]},{"category":"electricity","department":"State electricity department","department_local":{"hi":"विद्युत विभाग","en":"State electricity department","ta":"மின்சாரத் துறை","bn":"বিদ্যুৎ বিভাগ","mr":"वीज विभाग","te":"విద్యుత్ విభాగం"},"portal":"state","portal_url":"https://pgportal.gov.in/","portal_name":"CPGRAMS","sla_days":21,"hints":[]},{"category":"ration","department":"Food and Civil Supplies","department_local":{"hi":"खाद्य एवं आपूर्ति विभाग","en":"Food and Civil Supplies","ta":"உணவு வழங்கல் துறை","bn":"খাদ্য ও সরবরাহ বিভাগ","mr":"अन्न व नागरी पुरवठा","te":"ఆహార సరఫరా విభాగం"},"portal":"state","portal_url":"https://pgportal.gov.in/","portal_name":"CPGRAMS","sla_days":21,"hints":[]},{"category":"aadhaar","department":"UIDAI","department_local":{"hi":"यूआईडीएआई","en":"UIDAI","ta":"UIDAI","bn":"UIDAI","mr":"UIDAI","te":"UIDAI"},"portal":"CPGRAMS","portal_url":"https://pgportal.gov.in/","portal_name":"CPGRAMS","sla_days":21,"hints":[]},{"category":"pension","department":"Social welfare department","department_local":{"hi":"समाज कल्याण विभाग","en":"Social welfare department","ta":"சமூக நலத் துறை","bn":"সমাজকল্যাণ বিভাগ","mr":"समाजकल्याण विभाग","te":"సంక్షేమ విభాగం"},"portal":"state","portal_url":"https://pgportal.gov.in/","portal_name":"CPGRAMS","sla_days":21,"hints":[]},{"category":"police","department":"Local police (non-emergency)","department_local":{"hi":"स्थानीय पुलिस","en":"Local police (non-emergency)","ta":"உள்ளூர் காவல்","bn":"স্থানীয় পুলিশ","mr":"स्थानिक पोलीस","te":"స్థానిక పోలీసులు"},"portal":"state","portal_url":"https://pgportal.gov.in/","portal_name":"CPGRAMS","sla_days":21,"hints":[]},{"category":"other","department":"Public grievance portal","department_local":{"hi":"लोक शिकायत पोर्टल","en":"Public grievance portal","ta":"பொது குறைதீர்ப்பு","bn":"জনঅভিযোগ পোর্টাল","mr":"लोकतक्रार पोर्टल","te":"ప్రజా ఫిర్యాదు పోర్టల్"},"portal":"CPGRAMS","portal_url":"https://pgportal.gov.in/","portal_name":"CPGRAMS","sla_days":21,"hints":[]}]}
$routing$)::jsonb -> 'rules') as r
on conflict (category) do update set
  department = excluded.department,
  department_local = excluded.department_local,
  portal = excluded.portal,
  portal_url = excluded.portal_url,
  portal_name = excluded.portal_name,
  sla_days = excluded.sla_days,
  hints = excluded.hints;

alter table profiles drop constraint if exists profiles_language_check;
alter table profiles add constraint profiles_language_check
  check (preferred_language in ('hi','en','ta','bn','mr','te'));

------------------------------------------------------------------ indexes
-- "My complaints" list: RLS filters by user_id, app orders by created_at.
create index if not exists complaints_user_created_idx on complaints (user_id, created_at desc);
-- Status timeline per complaint.
create index if not exists complaint_events_complaint_created_idx on complaint_events (complaint_id, created_at);
-- Hourly overdue scan touches only pending rows: partial index keeps it O(log n + k).
create index if not exists complaints_pending_due_idx on complaints (due_at)
  where status in ('filed','in_progress');

------------------------------------------------------------------ reference ids
-- One row per IST day; the upsert is an atomic O(1) counter, so ids never collide.
create table if not exists reference_counters (
  day date primary key,
  last_value int not null
);
alter table reference_counters enable row level security; -- no policies: only the trigger touches it

create or replace function public.assign_reference_id()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  d date := (coalesce(new.created_at, now()) at time zone 'Asia/Kolkata')::date;
  n int;
begin
  -- Keep a well-formed, unused client id (the app shows it before sync).
  -- shortcut: two concurrent inserts with the same client id can still hit the unique index; move id generation fully server-side if that shows up.
  if new.reference_id ~ '^SHK-\d{6}-[0-9A-F]{4}$'
     and not exists (select 1 from complaints where reference_id = new.reference_id) then
    return new;
  end if;
  loop
    insert into reference_counters as rc (day, last_value) values (d, 1)
    on conflict (day) do update set last_value = rc.last_value + 1
    returning last_value into n;
    if n > 65535 then
      raise exception 'reference ids exhausted for %', d;
    end if;
    new.reference_id := 'SHK-' || to_char(d, 'YYMMDD') || '-' || lpad(upper(to_hex(n)), 4, '0');
    exit when not exists (select 1 from complaints where reference_id = new.reference_id);
  end loop;
  return new;
end;
$$;

drop trigger if exists complaints_reference_id on complaints;
create trigger complaints_reference_id
  before insert on complaints
  for each row execute function public.assign_reference_id(); -- runs before NOT NULL is checked, so clients may omit reference_id

------------------------------------------------------------------ escalation
-- The old signature was executable by anon/authenticated through Supabase's default
-- grants, so any user could mark every complaint overdue. Replace it.
drop function if exists public.mark_overdue(timestamptz);

create or replace function public.mark_overdue(p_now timestamptz default now(), p_user uuid default null)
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
    where status in ('filed', 'in_progress')
      and due_at <= p_now
      and (p_user is null or user_id = p_user)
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

revoke execute on function public.mark_overdue(timestamptz, uuid) from public, anon, authenticated;
grant execute on function public.mark_overdue(timestamptz, uuid) to service_role;

-- Demo "+21 days": a user may fast-forward the clock, but only for their own complaints.
create or replace function public.mark_my_overdue(p_now timestamptz default now())
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  uid uuid := auth.uid();
begin
  if uid is null then
    raise exception 'not authenticated' using errcode = '42501';
  end if;
  return public.mark_overdue(p_now, uid);
end;
$$;

revoke execute on function public.mark_my_overdue(timestamptz) from public, anon;
grant execute on function public.mark_my_overdue(timestamptz) to authenticated, service_role;

-- FR-9: hourly sweep runs straight in Postgres, no edge function hop.
create extension if not exists pg_cron;
select cron.schedule('mark-overdue-hourly', '0 * * * *', $$select public.mark_overdue()$$);

------------------------------------------------------------------ RLS
-- (select auth.uid()) is evaluated once per query instead of once per row.
drop policy if exists "own profile" on profiles;
create policy "own profile" on profiles
  for all to authenticated
  using ((select auth.uid()) = id) with check ((select auth.uid()) = id);

drop policy if exists "own complaints" on complaints;
create policy "own complaints" on complaints
  for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

drop policy if exists "own events" on complaint_events;
create policy "own events" on complaint_events
  for all to authenticated
  using (exists (select 1 from complaints c where c.id = complaint_id and c.user_id = (select auth.uid())))
  with check (exists (select 1 from complaints c where c.id = complaint_id and c.user_id = (select auth.uid())));

------------------------------------------------------------------ storage
update storage.buckets set file_size_limit = 2097152, allowed_mime_types = array['audio/*']
  where id = 'voice-notes';
update storage.buckets set file_size_limit = 5242880, allowed_mime_types = array['image/*']
  where id = 'complaint-photos';
-- TTS cache is written and signed by the speak function (service role) only.
insert into storage.buckets (id, name, public) values ('tts-cache', 'tts-cache', false)
  on conflict (id) do nothing;

-- Objects live under "<user id>/..." in both user buckets.
drop policy if exists "own voice notes" on storage.objects;
create policy "own voice notes" on storage.objects
  for all to authenticated
  using (bucket_id = 'voice-notes' and (storage.foldername(name))[1] = (select auth.uid())::text)
  with check (bucket_id = 'voice-notes' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "own photos" on storage.objects;
create policy "own photos" on storage.objects
  for all to authenticated
  using (bucket_id = 'complaint-photos' and (storage.foldername(name))[1] = (select auth.uid())::text)
  with check (bucket_id = 'complaint-photos' and (storage.foldername(name))[1] = (select auth.uid())::text);

------------------------------------------------------------------ realtime
do $$
begin
  if not exists (select 1 from pg_publication_tables
                 where pubname = 'supabase_realtime' and tablename = 'complaints') then
    alter publication supabase_realtime add table complaints;
  end if;
  if not exists (select 1 from pg_publication_tables
                 where pubname = 'supabase_realtime' and tablename = 'complaint_events') then
    alter publication supabase_realtime add table complaint_events;
  end if;
end;
$$;
