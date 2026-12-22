-- Apply after 001. Account deletion deliberately requires resolution of active exchanges.
create table public.join_attempts(user_id uuid primary key references auth.users(id) on delete cascade, window_start timestamptz not null, attempts integer not null);
alter table public.join_attempts enable row level security;
revoke all on public.join_attempts from public,anon,authenticated;
-- Return errors as data so failed attempts are committed, not rolled back.
create function public.try_join_circle(p_code text,p_name text) returns jsonb language plpgsql security definer set search_path='' as $$
declare n integer; gid uuid; begin
if auth.uid() is null then raise exception 'Sign in required'; end if;
insert into public.join_attempts values(auth.uid(),now(),1) on conflict(user_id) do update set attempts=case when public.join_attempts.window_start < now()-interval '10 minutes' then 1 else least(public.join_attempts.attempts+1,100) end, window_start=case when public.join_attempts.window_start < now()-interval '10 minutes' then now() else public.join_attempts.window_start end returning attempts into n;
if n>15 then return jsonb_build_object('error','Too many attempts. Try again later.'); end if;
begin gid:=public.join_circle(p_code,p_name); exception when others then return jsonb_build_object('error','Unable to join. Check the code and name, or ask your organizer.'); end;
return jsonb_build_object('id',gid); end $$;
revoke execute on function public.join_circle(text,text) from authenticated;
create function public.update_circle(p_id uuid,p_name text,p_budget numeric,p_currency text,p_date date) returns void language plpgsql security definer set search_path='' as $$ begin
update public.groups set name=trim(p_name),budget=p_budget,currency=p_currency,exchange_date=p_date where id=p_id and owner=auth.uid() and status='open'; if not found then raise exception 'Not authorized or circle closed'; end if; end $$;
create function public.delete_circle(p_id uuid) returns void language plpgsql security definer set search_path='' as $$ begin
perform 1 from public.groups where id=p_id and owner=auth.uid() for update; if not found then raise exception 'Not authorized'; end if;
delete from public.assignments where group_id=p_id; delete from public.groups where id=p_id; end $$;
create function public.leave_circle(p_id uuid) returns void language plpgsql security definer set search_path='' as $$ declare g public.groups%rowtype; begin
select * into g from public.groups where id=p_id for update; if auth.uid() is null or not found or g.owner=auth.uid() or g.status<>'open' then raise exception 'Cannot leave this circle'; end if;
delete from public.members where group_id=p_id and user_id=auth.uid(); if not found then raise exception 'Not a member'; end if; end $$;
create function public.delete_my_account() returns void language plpgsql security definer set search_path='' as $$ declare uid uuid:=auth.uid(); begin
if uid is null then raise exception 'Sign in required'; end if;
-- Do not silently destroy other participants’ exchanges.
if exists(select 1 from public.groups where owner=uid) or exists(select 1 from public.members where user_id=uid) then raise exception 'Delete your owned circles and leave open circles first. For completed circles ask the organizer to delete the circle.'; end if;
delete from public.audit_events where actor=uid; delete from auth.users where id=uid; end $$;
revoke all on function public.try_join_circle(text,text),public.update_circle(uuid,text,numeric,text,date),public.delete_circle(uuid),public.leave_circle(uuid),public.delete_my_account() from public,anon;
grant execute on function public.try_join_circle(text,text),public.update_circle(uuid,text,numeric,text,date),public.delete_circle(uuid),public.leave_circle(uuid),public.delete_my_account() to authenticated;
