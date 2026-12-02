-- Controle de Gado: rodar uma vez no Supabase (SQL Editor > New query > colar > Run)
create table if not exists public.gado_animais(
  fazenda text not null,
  id text not null,
  data jsonb not null,
  atualizado timestamptz not null default now(),
  primary key (fazenda, id)
);
-- Ninguém acessa a tabela direto; só pelas duas funções abaixo, que exigem o código da fazenda.
alter table public.gado_animais enable row level security;

create or replace function public.gado_pull(p_fazenda text, p_desde timestamptz default null)
returns table(id text, data jsonb, atualizado timestamptz)
language sql security definer set search_path = public as $$
  select g.id, g.data, g.atualizado from public.gado_animais g
  where length(p_fazenda) >= 12 and g.fazenda = p_fazenda
    and g.atualizado > coalesce(p_desde, 'epoch'::timestamptz)
  order by g.atualizado
$$;

create or replace function public.gado_push(p_fazenda text, p_rows jsonb)
returns timestamptz
language plpgsql security definer set search_path = public as $$
declare t timestamptz := clock_timestamp();
begin
  if length(p_fazenda) < 12 then raise exception 'codigo da fazenda invalido'; end if;
  insert into public.gado_animais(fazenda, id, data, atualizado)
  select p_fazenda, r->>'id', r, t from jsonb_array_elements(p_rows) r
  on conflict (fazenda, id) do update set data = excluded.data, atualizado = t;
  return t;
end $$;

revoke all on function public.gado_pull(text, timestamptz) from public;
revoke all on function public.gado_push(text, jsonb) from public;
grant execute on function public.gado_pull(text, timestamptz) to anon, authenticated;
grant execute on function public.gado_push(text, jsonb) to anon, authenticated;
