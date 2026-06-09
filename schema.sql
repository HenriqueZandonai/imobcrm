-- ============================================================
-- ImobCRM — Schema Supabase
-- Execute isso no SQL Editor do seu projeto Supabase
-- ============================================================

-- Tabela de leads
create table if not exists public.leads (
  id uuid default gen_random_uuid() primary key,
  nome text not null,
  telefone text not null,
  cidade text,
  estado text default 'SC',
  origem text,
  empreendimento text,
  tipo_imovel text,
  faixa_valor numeric,
  faixa_renda text,
  prazo_compra text,
  corretor text,
  etapa text default 'Lead Recebido',
  observacoes text,
  possui_entrada boolean default false,
  visitou boolean default false,
  responde_rapido boolean default false,
  perdido boolean default false,
  motivo_perda text,
  historico jsonb default '[]'::jsonb,
  data_cadastro text,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

-- Tabela de metas
create table if not exists public.metas (
  id uuid default gen_random_uuid() primary key,
  corretor text not null unique,
  vendas integer default 5,
  vgv numeric default 2000000,
  visitas integer default 20,
  propostas integer default 15,
  updated_at timestamp with time zone default now()
);

-- Inserir metas padrão para cada corretor
insert into public.metas (corretor, vendas, vgv, visitas, propostas)
values
  ('Henrique', 5, 2000000, 20, 15),
  ('Carla',    5, 2000000, 20, 15),
  ('Kaluto',   5, 2000000, 20, 15),
  ('Vicenzo',  5, 2000000, 20, 15)
on conflict (corretor) do nothing;

-- Habilitar RLS (Row Level Security) - acesso público por enquanto
alter table public.leads enable row level security;
alter table public.metas enable row level security;

-- Políticas de acesso (anon pode ler e escrever)
create policy "allow_all_leads" on public.leads for all using (true) with check (true);
create policy "allow_all_metas" on public.metas for all using (true) with check (true);

-- Função para atualizar updated_at automaticamente
create or replace function public.handle_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

create trigger leads_updated_at before update on public.leads
  for each row execute procedure public.handle_updated_at();

create trigger metas_updated_at before update on public.metas
  for each row execute procedure public.handle_updated_at();
