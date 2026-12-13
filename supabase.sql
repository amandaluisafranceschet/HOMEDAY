-- HomeDay: execute este arquivo uma vez no SQL Editor de um projeto Supabase novo.
-- Nenhuma credencial secreta deve ser colocada no GitHub.
begin;
create table if not exists public.homeday_households (
 id uuid primary key default gen_random_uuid(),
 name text not null default 'Amanda & Rafael',
 invite uuid not null unique default gen_random_uuid(),
 document jsonb not null check(jsonb_typeof(document)='object' and document->>'schema'='1'),
 version bigint not null default 0 check(version>=0),
 created_at timestamptz not null default now()
);
create table if not exists public.homeday_members (
 user_id uuid primary key references auth.users(id) on delete cascade,
 household_id uuid not null references public.homeday_households(id) on delete cascade,
 joined_at timestamptz not null default now()
);
alter table public.homeday_households enable row level security;
alter table public.homeday_members enable row level security;
revoke all on public.homeday_households,public.homeday_members from public,anon,authenticated;
grant select on public.homeday_households,public.homeday_members to authenticated;
grant update(document,version) on public.homeday_households to authenticated;
drop policy if exists homeday_member_self on public.homeday_members;
create policy homeday_member_self on public.homeday_members for select to authenticated using(user_id=(select auth.uid()));
drop policy if exists homeday_house_read on public.homeday_households;
create policy homeday_house_read on public.homeday_households for select to authenticated using(exists(select 1 from public.homeday_members m where m.household_id=homeday_households.id and m.user_id=(select auth.uid())));
drop policy if exists homeday_house_update on public.homeday_households;
create policy homeday_house_update on public.homeday_households for update to authenticated using(exists(select 1 from public.homeday_members m where m.household_id=homeday_households.id and m.user_id=(select auth.uid()))) with check(exists(select 1 from public.homeday_members m where m.household_id=homeday_households.id and m.user_id=(select auth.uid())));
-- Confere versão em cada gravação e impede versões arbitrárias. O cliente também compara
-- a versão anterior no filtro PATCH para evitar perder alterações simultâneas.
create or replace function public.homeday_version_guard() returns trigger language plpgsql set search_path='' as $$
begin
 if new.document is distinct from old.document or new.version is distinct from old.version then
  if new.version<>old.version+1 then raise exception 'Versão inválida'; end if;
 end if;
 return new;
end;$$;
drop trigger if exists homeday_version_guard on public.homeday_households;
create trigger homeday_version_guard before update on public.homeday_households for each row execute function public.homeday_version_guard();
create or replace function public.homeday_create(initial_document jsonb) returns uuid language plpgsql security definer set search_path='' as $$
declare h uuid; u uuid:=auth.uid();
begin
 if u is null then raise exception 'Login necessário'; end if;
 if exists(select 1 from public.homeday_members where user_id=u) then raise exception 'Você já pertence a uma casa'; end if;
 if initial_document->>'schema' is distinct from '1' then raise exception 'Documento inválido'; end if;
 insert into public.homeday_households(document) values(initial_document) returning id into h;
 insert into public.homeday_members(user_id,household_id) values(u,h);
 return h;
end;$$;
create or replace function public.homeday_join(invite_code text) returns uuid language plpgsql security definer set search_path='' as $$
declare h uuid; u uuid:=auth.uid();
begin
 if u is null then raise exception 'Login necessário'; end if;
 if exists(select 1 from public.homeday_members where user_id=u) then raise exception 'Você já pertence a uma casa'; end if;
 select id into h from public.homeday_households where invite::text=lower(trim(invite_code)) for update;
 if h is null then raise exception 'Convite inválido'; end if;
 if (select count(*) from public.homeday_members where household_id=h)>=2 then raise exception 'A casa já possui dois membros'; end if;
 insert into public.homeday_members(user_id,household_id) values(u,h);
 -- Convite de uso único: o código antigo não permite novos acessos.
 update public.homeday_households set invite=gen_random_uuid() where id=h;
 return h;
end;$$;
create or replace function public.homeday_rotate_invite() returns uuid language plpgsql security definer set search_path='' as $$
declare new_code uuid; u uuid:=auth.uid();
begin
 if u is null then raise exception 'Login necessário'; end if;
 update public.homeday_households h set invite=gen_random_uuid() where exists(select 1 from public.homeday_members m where m.user_id=u and m.household_id=h.id) returning invite into new_code;
 if new_code is null then raise exception 'Casa não encontrada'; end if;
 return new_code;
end;$$;
revoke all on function public.homeday_create(jsonb), public.homeday_join(text), public.homeday_rotate_invite() from public,anon,authenticated;
grant execute on function public.homeday_create(jsonb),public.homeday_join(text),public.homeday_rotate_invite() to authenticated;
commit;
