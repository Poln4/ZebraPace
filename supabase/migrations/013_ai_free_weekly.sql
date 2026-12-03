-- One free AI use per account per week for chosen tasks (decided
-- 2026-12-03 for ZebraPace's weekly summary; ZebraUp's narrative stays
-- credits only). The ai-generate Edge Function tries the free use first
-- and spends a credit (migration 012) only when this week's free use is
-- already taken.
--
--   use_free_ai     claims this week's free use for a task, in a single
--                   statement, so two requests at once can't both get it.
--                   Returns the week it counted for (Monday, UTC), or null
--                   when it was already used.
--   refund_free_ai  gives it back when the model call fails or declines.
--
-- The week is decided here, from the database clock, never by the phone.
-- Only the service role (the Edge Function) may call these or touch the
-- table; nobody can grant themselves free uses through the API. Rows go
-- away with the account (auth.users → cascade). Nothing about the request
-- itself is stored.
--
-- Run in the Supabase Dashboard → SQL Editor after 012. Safe to re-run.

create table if not exists public.ai_free_uses (
  user_id uuid not null references auth.users(id) on delete cascade,
  task text not null check (char_length(task) <= 50),
  week_start date not null,
  created_at timestamptz not null default now(),
  primary key (user_id, task, week_start)
);

alter table public.ai_free_uses enable row level security;
-- No policies: clients can't read or write it. New tables in this project
-- get no grants automatically, not even for service_role (see 004, 010).
revoke all on public.ai_free_uses from anon, authenticated;
grant select, insert, delete on public.ai_free_uses to service_role;

create or replace function public.use_free_ai(p_user_id uuid, p_task text)
returns date
language plpgsql
security definer
set search_path = public
as $$
declare
  v_week date := date_trunc('week', timezone('utc', now()))::date;
begin
  insert into public.ai_free_uses (user_id, task, week_start)
  values (p_user_id, p_task, v_week)
  on conflict do nothing;
  if found then
    return v_week;
  end if;
  return null;
end;
$$;

create or replace function public.refund_free_ai(p_user_id uuid, p_task text, p_week_start date)
returns void
language sql
security definer
set search_path = public
as $$
  delete from public.ai_free_uses
  where user_id = p_user_id and task = p_task and week_start = p_week_start;
$$;

revoke all on function public.use_free_ai(uuid, text) from public, anon, authenticated;
revoke all on function public.refund_free_ai(uuid, text, date) from public, anon, authenticated;
grant execute on function public.use_free_ai(uuid, text) to service_role;
grant execute on function public.refund_free_ai(uuid, text, date) to service_role;
