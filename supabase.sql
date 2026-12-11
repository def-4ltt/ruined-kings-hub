-- Ruined Kings Hub — banco no Supabase
-- Rode tudo de uma vez no SQL Editor do projeto (ou deixe o Claude rodar pelo conector).
-- TROQUE o e-mail do mestre na linha marcada antes de rodar.

create table if not exists public.membros (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email   text,
  papel   text not null default 'jogador' check (papel in ('mestre','jogador')),
  criado  timestamptz not null default now()
);

create table if not exists public.docs (
  col        text not null check (col in ('fichas','forja','antagonistas')),
  id         text not null,
  data       jsonb not null,
  updated_by uuid default auth.uid(),
  updated_at timestamptz not null default now(),
  primary key (col, id)
);

-- e-mail do mestre: vira 'mestre' ao criar a conta  <<< TROQUE AQUI
create or replace function public.rk_email_mestre() returns text language sql immutable as $$
  select 'email-do-mestre@exemplo.com'::text
$$;

create or replace function public.rk_novo_membro() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.membros(user_id, email, papel)
  values (new.id, new.email, case when lower(new.email) = lower(public.rk_email_mestre()) then 'mestre' else 'jogador' end)
  on conflict (user_id) do nothing;
  return new;
end $$;

drop trigger if exists rk_on_signup on auth.users;
create trigger rk_on_signup after insert on auth.users
  for each row execute function public.rk_novo_membro();

-- contas que já existiam antes deste script
insert into public.membros(user_id, email, papel)
select id, email, case when lower(email) = lower(public.rk_email_mestre()) then 'mestre' else 'jogador' end
from auth.users on conflict (user_id) do nothing;

create or replace function public.rk_is_mestre() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.membros where user_id = auth.uid() and papel = 'mestre')
$$;

alter table public.membros enable row level security;
alter table public.docs    enable row level security;

drop policy if exists membros_ler on public.membros;
create policy membros_ler on public.membros for select to authenticated
  using (user_id = auth.uid() or public.rk_is_mestre());
drop policy if exists membros_mestre on public.membros;
create policy membros_mestre on public.membros for update to authenticated
  using (public.rk_is_mestre()) with check (public.rk_is_mestre());

-- leitura: fichas para qualquer membro logado; forja e antagonistas só o mestre
drop policy if exists docs_ler on public.docs;
create policy docs_ler on public.docs for select to authenticated
  using (col = 'fichas' or public.rk_is_mestre());

-- escrita: mestre em tudo; jogador só na própria ficha (fichas/<id do usuário>)
drop policy if exists docs_inserir on public.docs;
create policy docs_inserir on public.docs for insert to authenticated
  with check (public.rk_is_mestre() or (col = 'fichas' and id = auth.uid()::text));
drop policy if exists docs_alterar on public.docs;
create policy docs_alterar on public.docs for update to authenticated
  using (public.rk_is_mestre() or (col = 'fichas' and id = auth.uid()::text))
  with check (public.rk_is_mestre() or (col = 'fichas' and id = auth.uid()::text));
drop policy if exists docs_apagar on public.docs;
create policy docs_apagar on public.docs for delete to authenticated
  using (public.rk_is_mestre() or (col = 'fichas' and id = auth.uid()::text));

-- atualização ao vivo
do $$ begin
  alter publication supabase_realtime add table public.docs;
exception when duplicate_object then null; end $$;
