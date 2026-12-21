-- nmnm 인명사전 (2026-12-21)
-- 국적(나라풍) 태그: 고대 로마풍처럼 시대도 여기에 이름으로
create table if not exists nmnm_nation (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null,
  sort int not null default 0,
  created_at timestamptz not null default now(),
  unique (user_id, name)
);
-- 이름: 구분(sur 성 / given 이름), 성별(m 남 / f 여 / u 공용)
create table if not exists nmnm_name (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  kind text not null check (kind in ('sur','given')),
  gender text not null default 'u' check (gender in ('m','f','u')),
  nation_id uuid references nmnm_nation(id) on delete set null,
  ko text not null,
  en text,
  orig text,
  memo text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists nmnm_name_user_ko on nmnm_name (user_id, ko);
alter table nmnm_nation enable row level security;
alter table nmnm_name enable row level security;
create policy nmnm_nation_own on nmnm_nation for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy nmnm_name_own on nmnm_name for all using (user_id = auth.uid()) with check (user_id = auth.uid());

-- 2026-12-21 출처 칸 추가 (커넥터로 실행함)
alter table public.nmnm_name add column if not exists source text;

-- 2026-12-21 풀네임 표 (커넥터로 실행함)
create table if not exists public.nmnm_full (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  ko text not null, en text, orig text,
  nation_id uuid references public.nmnm_nation(id) on delete set null,
  gender text not null default 'u' check (gender in ('m','f','u')),
  source text, memo text,
  parts jsonb not null default '[]'::jsonb,   -- [{ko,en,orig,kind,name_id,pat:{ko,en}}]
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
alter table public.nmnm_full enable row level security;
create policy "nmnm_full own" on public.nmnm_full for all using (user_id = auth.uid()) with check (user_id = auth.uid());
