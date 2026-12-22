-- Run as postgres on disposable migrated database; all fixtures rolled back.
begin;
insert into auth.users(id,email) values ('00000000-0000-4000-8000-000000000001','sc-test1@example.invalid'),('00000000-0000-4000-8000-000000000002','sc-test2@example.invalid'),('00000000-0000-4000-8000-000000000003','sc-test3@example.invalid');
set local role authenticated;
select set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000001',true);
select set_config('sc.test_gid',public.create_circle('Test circle','TEST2345',null,'INR',null,true,'Owner')::text,true);
select set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000002',true);
select public.try_join_circle('TEST2345','Second');
select set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000003',true);
select public.try_join_circle('TEST2345','Third');
do $$ begin
 if has_table_privilege(current_user,'public.assignments','SELECT') then raise exception 'Direct assignment access'; end if;
 if has_function_privilege(current_user,'public.join_circle(text,text)','EXECUTE') then raise exception 'Throttle bypass'; end if;
 begin perform public.run_draw(current_setting('sc.test_gid')::uuid); raise exception 'Unexpected success'; exception when others then if sqlerrm <> 'Not authorized' then raise; end if; end;
end $$;
select set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000001',true);
select public.run_draw(current_setting('sc.test_gid')::uuid);
select public.run_draw(current_setting('sc.test_gid')::uuid);
do $$ begin if public.my_match(current_setting('sc.test_gid')::uuid) is null then raise exception 'Missing match'; end if; end $$;
reset role;
do $$ begin if (select count(*) from public.assignments where group_id=current_setting('sc.test_gid')::uuid)<>3 then raise exception 'Wrong assignment count'; end if; end $$;
set local role authenticated;
select set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000002',true);
select public.delete_my_account();
do $$ begin begin perform public.my_groups(); raise exception 'Stale identity accepted'; exception when others then if sqlerrm <> 'Sign in required' then raise; end if; end; end $$;
reset role;
do $$ begin if not exists(select 1 from public.members where group_id=current_setting('sc.test_gid')::uuid and name='Former participant') then raise exception 'Missing tombstone'; end if; end $$;
do $$ begin
 if exists(select 1 from public.assignments where group_id=current_setting('sc.test_gid')::uuid and giver=recipient) then raise exception 'Self assignment'; end if;
 if (select count(distinct recipient) from public.assignments where group_id=current_setting('sc.test_gid')::uuid)<>3 then raise exception 'Duplicate recipient'; end if;
end $$;
rollback;
select 'PASS: all assertions completed; fixtures rolled back' as result;
