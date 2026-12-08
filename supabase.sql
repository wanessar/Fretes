-- Gestão de Fretes: tabelas e regras de acesso (cole no SQL Editor do Supabase e clique em Run)
-- Antes de rodar, troque os 3 e-mails do final pelos e-mails de quem vai lançar fretes.

create table if not exists public.fretes (no int primary key, data jsonb not null, atualizado_em timestamptz default now());
create table if not exists public.cadastros (id text primary key, itens jsonb not null default '[]');
create table if not exists public.editores (email text primary key);

alter table public.fretes enable row level security;
alter table public.cadastros enable row level security;
alter table public.editores enable row level security;

-- Leitura: qualquer pessoa com o link (gestores sem senha)
drop policy if exists "ler fretes" on public.fretes;
drop policy if exists "ler cadastros" on public.cadastros;
create policy "ler fretes" on public.fretes for select to anon, authenticated using (true);
create policy "ler cadastros" on public.cadastros for select to anon, authenticated using (true);

-- Cada pessoa logada só enxerga a própria linha em "editores" (assim o site sabe se ela pode lançar)
drop policy if exists "ver propria permissao" on public.editores;
create policy "ver propria permissao" on public.editores for select to authenticated using (lower(email) = lower(auth.jwt()->>'email'));

-- Gravação: somente os editores
drop policy if exists "editores gravam fretes" on public.fretes;
drop policy if exists "editores gravam cadastros" on public.cadastros;
create policy "editores gravam fretes" on public.fretes for all to authenticated
  using (exists (select 1 from public.editores e where lower(e.email) = lower(auth.jwt()->>'email')))
  with check (exists (select 1 from public.editores e where lower(e.email) = lower(auth.jwt()->>'email')));
create policy "editores gravam cadastros" on public.cadastros for all to authenticated
  using (exists (select 1 from public.editores e where lower(e.email) = lower(auth.jwt()->>'email')))
  with check (exists (select 1 from public.editores e where lower(e.email) = lower(auth.jwt()->>'email')));

insert into public.editores (email) values ('EMAIL1@empresa.com'), ('EMAIL2@empresa.com'), ('EMAIL3@empresa.com')
on conflict do nothing;

alter publication supabase_realtime add table public.fretes, public.cadastros;
