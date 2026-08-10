-- ============================================================
-- FixMate DB Schema (Supabase / PostgreSQL)
-- PRD 기준 5개 테이블 + RLS(Row Level Security) 정책
-- ============================================================

-- 확장 기능: 위치 기반 쿼리(반경 5km 매칭)를 위한 PostGIS
create extension if not exists postgis;

-- 1. Users --------------------------------------------------
create table if not exists public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'customer' check (role in ('customer', 'tech', 'admin')),
  nickname text not null,
  points integer not null default 0,
  location_geo geography(Point, 4326), -- 위도/경도
  app_noti_enabled boolean not null default false, -- 앱 내부 알림 발송 여부(서버측 스위치)
  agreed_terms_version text, -- 필수 동의 약관 버전
  created_at timestamptz not null default now()
);

-- 2. Tech_Profiles --------------------------------------------
create table if not exists public.tech_profiles (
  tech_id uuid primary key references public.users(id) on delete cascade,
  shop_name text not null,
  business_number text not null,
  rating numeric(2,1) not null default 5.0,
  is_verified boolean not null default false,
  created_at timestamptz not null default now()
);

-- 3. PC_Profiles ------------------------------------------------
create table if not exists public.pc_profiles (
  pc_id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  cpu_model text,
  ram_capacity text,
  gpu_model text,
  storage_info text,
  registered_at timestamptz not null default now()
);

-- 4. Repair_Matches (핵심 - 에스크로 결제/상태 관리) --------------
create table if not exists public.repair_matches (
  match_id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.users(id),
  tech_id uuid references public.users(id), -- 수락 전 NULL
  symptom_tags text[] not null default '{}',
  ai_estimated_price integer not null,
  final_price integer,
  status text not null default 'pending'
    check (status in ('pending','matched','in_progress','completed','canceled')),
  created_at timestamptz not null default now()
);

-- 5. Community_Posts ---------------------------------------------
create table if not exists public.community_posts (
  post_id uuid primary key default gen_random_uuid(),
  author_id uuid not null references public.users(id),
  title text not null,
  content text not null,
  image_urls text[] default '{}',
  reward_points integer not null default 0,
  is_resolved boolean not null default false,
  created_at timestamptz not null default now()
);

-- ============================================================
-- RLS 활성화 및 기본 정책
-- ============================================================
alter table public.users enable row level security;
alter table public.tech_profiles enable row level security;
alter table public.pc_profiles enable row level security;
alter table public.repair_matches enable row level security;
alter table public.community_posts enable row level security;

-- users: 본인 행만 수정, 전체 조회는 허용(닉네임 등 공개 정보)
create policy "users_select_all" on public.users for select using (true);
create policy "users_update_own" on public.users for update using (auth.uid() = id);

-- pc_profiles: 본인 소유 데이터만 CRUD
create policy "pc_profiles_owner_crud" on public.pc_profiles
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- repair_matches: 요청자 또는 배정 기사만 조회/수정 가능
create policy "matches_select_participant" on public.repair_matches
  for select using (auth.uid() = customer_id or auth.uid() = tech_id);
create policy "matches_insert_customer" on public.repair_matches
  for insert with check (auth.uid() = customer_id);
create policy "matches_update_participant" on public.repair_matches
  for update using (auth.uid() = customer_id or auth.uid() = tech_id);

-- community_posts: 조회는 전체 공개, 쓰기/수정은 작성자만
create policy "posts_select_all" on public.community_posts for select using (true);
create policy "posts_crud_owner" on public.community_posts
  for all using (auth.uid() = author_id) with check (auth.uid() = author_id);

-- 반경 5km 내 기사 조회용 함수 (매칭 요청 시 호출)
create or replace function public.find_nearby_techs(
  customer_lat double precision,
  customer_lng double precision,
  radius_km double precision default 5
)
returns table (tech_id uuid, shop_name text, rating numeric, distance_km double precision)
language sql stable
as $$
  select
    tp.tech_id,
    tp.shop_name,
    tp.rating,
    st_distance(u.location_geo, st_setsrid(st_makepoint(customer_lng, customer_lat), 4326)::geography) / 1000 as distance_km
  from public.tech_profiles tp
  join public.users u on u.id = tp.tech_id
  where tp.is_verified = true
    and st_dwithin(u.location_geo, st_setsrid(st_makepoint(customer_lng, customer_lat), 4326)::geography, radius_km * 1000)
  order by distance_km asc;
$$;
