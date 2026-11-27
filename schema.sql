create table if not exists public.workspaces (
 user_id uuid primary key references auth.users(id) on delete cascade,
 state jsonb not null check (jsonb_typeof(state) = 'object'),
 revision integer not null default 1,
 updated_at timestamptz not null default now()
);
alter table public.workspaces enable row level security;
revoke all on public.workspaces from anon, authenticated;
grant select, insert, update on public.workspaces to authenticated;
create policy "read own workspace" on public.workspaces for select to authenticated using (auth.uid() = user_id);
create policy "insert own workspace" on public.workspaces for insert to authenticated with check (auth.uid() = user_id);
create policy "update own workspace" on public.workspaces for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create or replace function public.save_workspace(p_state jsonb, p_revision integer)
returns integer language plpgsql security invoker set search_path = '' as $$
declare result integer;
begin
 if auth.uid() is null then raise exception 'Authentication required'; end if;
 if jsonb_typeof(p_state) is distinct from 'object' or jsonb_typeof(p_state->'items') is distinct from 'array' or jsonb_typeof(p_state->'history') is distinct from 'array' then raise exception 'Invalid workspace'; end if;
 if p_revision = 0 then
 insert into public.workspaces(user_id,state,revision) values(auth.uid(),p_state,1) on conflict(user_id) do nothing returning revision into result;
 else
 update public.workspaces set state=p_state, revision=revision+1, updated_at=now() where user_id=auth.uid() and revision=p_revision returning revision into result;
 end if;
 return result;
end; $$;
revoke all on function public.save_workspace(jsonb,integer) from public, anon;
grant execute on function public.save_workspace(jsonb,integer) to authenticated;
