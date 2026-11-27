-- Make the app's two writes idempotent so its offline queue can retry them safely.

-- 1. Saving a complaint = one upsert. The "filed" event is logged here, in the same
--    transaction, instead of by a second client request that could fail or repeat.
create or replace function public.log_filed_event()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  insert into complaint_events (complaint_id, type, status, body)
  values (new.id, 'status_change', 'filed', 'Complaint filed');
  return null;
end;
$$;

drop trigger if exists complaints_filed_event on complaints;
create trigger complaints_filed_event
  after insert on complaints
  for each row execute function public.log_filed_event();

-- 2. Appealing = one atomic call. Re-running it after a lost response is a no-op,
--    so the appeal event is never duplicated. RLS still applies (security invoker).
create or replace function public.record_appeal(p_complaint_id uuid, p_body text)
returns boolean
language plpgsql
security invoker
set search_path = public
as $$
begin
  update complaints set status = 'appealed'
  where id = p_complaint_id and status <> 'appealed';
  if not found then
    return false;
  end if;
  insert into complaint_events (complaint_id, type, status, body)
  values (p_complaint_id, 'appeal', 'appealed', left(p_body, 6000));
  return true;
end;
$$;

revoke execute on function public.record_appeal(uuid, text) from public, anon;
grant execute on function public.record_appeal(uuid, text) to authenticated;
