-- 우리 가족 가계부: Supabase 초기 설정 (SQL Editor 에 붙여넣고 Run 한 번)
-- 가계부 내용은 각자의 기기에서 암호화된 뒤 저장되므로, 이 표에는 알아볼 수 없는 값만 들어갑니다.

create table if not exists public.ledger_docs (
  id          text primary key,              -- meta / acc:아이디 / data:아이디 / cal:일정
  body        jsonb not null,
  updated_at  timestamptz not null default now()
);

alter table public.ledger_docs enable row level security;

-- 가족 공용 계정(로그인한 사용자)에게 표 사용 권한 주기 (외부인 anon 에게는 주지 않음)
revoke all on table public.ledger_docs from anon;
grant select, insert, update, delete on table public.ledger_docs to authenticated;

-- 로그인한 사용자(= 가족 공용 계정)만 읽고 쓸 수 있습니다.
-- ⚠️ Authentication → Sign In / Providers 에서 "Allow new users to sign up" 을 반드시 꺼 두세요.
drop policy if exists "family read"   on public.ledger_docs;
drop policy if exists "family insert" on public.ledger_docs;
drop policy if exists "family update" on public.ledger_docs;
drop policy if exists "family delete" on public.ledger_docs;
create policy "family read"   on public.ledger_docs for select to authenticated using (true);
create policy "family insert" on public.ledger_docs for insert to authenticated with check (true);
create policy "family update" on public.ledger_docs for update to authenticated using (true) with check (true);
create policy "family delete" on public.ledger_docs for delete to authenticated using (true);

-- 실시간 반영(다른 기기에서 바뀐 내용을 바로 받기)
alter table public.ledger_docs replica identity full;
do $$ begin
  alter publication supabase_realtime add table public.ledger_docs;
exception when duplicate_object then null; end $$;
