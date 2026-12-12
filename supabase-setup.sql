-- ============================================================
-- 우리 가족 책장 — Supabase 테이블 만들기
-- 사용법: Supabase 대시보드 왼쪽 메뉴 "SQL Editor"를 열고,
--         이 파일 내용을 전부 복사해서 붙여넣은 뒤 "Run"을 누르세요.
-- (이미 만들어진 테이블이 있으면 건너뛰므로, 다시 실행해도 안전합니다.)
-- ============================================================

-- 1) 책 기록 테이블
create table if not exists public.books (
  id          uuid primary key default gen_random_uuid(),
  family_code text not null,               -- 가족 코드 (같은 코드를 쓴 폰끼리 공유)
  member      text not null,               -- dad / mom / juha / juho
  title       text not null,
  author      text default '',
  status      text not null default 'reading',  -- reading(읽는 중) / finished(완독)
  rating      int  not null default 0,          -- 별점 0~5
  start_date  date,
  finish_date date,
  memo        text default '',
  created_at  timestamptz not null default now()
);

-- 2) 위시리스트(읽고 싶은 책) 테이블
create table if not exists public.wishlist (
  id          uuid primary key default gen_random_uuid(),
  family_code text not null,
  member      text not null,
  title       text not null,
  author      text default '',
  memo        text default '',
  created_at  timestamptz not null default now()
);

-- 3) 월 목표 테이블 (사람마다 한 줄)
create table if not exists public.goals (
  family_code  text not null,
  member       text not null,
  monthly_goal int  not null default 0,
  primary key (family_code, member)
);

-- 4) 빠른 조회를 위한 색인
create index if not exists books_family_idx    on public.books    (family_code);
create index if not exists wishlist_family_idx on public.wishlist (family_code);

-- ============================================================
-- 5) 접근 정책 (RLS)
-- 가족용 단순 정책입니다: 앱에 들어 있는 anon 키로
-- 읽기/추가/수정/삭제가 모두 가능합니다.
-- 즉, 앱 주소와 가족 코드를 아는 사람은 기록을 볼 수 있으니
-- 가족 코드에 비밀번호·계좌 같은 민감한 내용은 쓰지 마세요.
-- 독서 기록처럼 가벼운 정보만 담는 용도로 설계됐습니다.
-- ============================================================
alter table public.books    enable row level security;
alter table public.wishlist enable row level security;
alter table public.goals    enable row level security;

drop policy if exists "family books all"    on public.books;
drop policy if exists "family wishlist all" on public.wishlist;
drop policy if exists "family goals all"    on public.goals;

create policy "family books all" on public.books
  for all to anon
  using (true) with check (true);

create policy "family wishlist all" on public.wishlist
  for all to anon
  using (true) with check (true);

create policy "family goals all" on public.goals
  for all to anon
  using (true) with check (true);

-- 끝! 이제 README.md의 다음 단계(URL과 anon key를 index.html에 넣기)로 가세요.
