-- Spending AI credits (business_plan.md § 4.5). Migration 011 added the
-- balance and the purchase ledger; this adds the two moves the
-- `ai-generate` Edge Function makes around each model call:
--
--   spend_ai_credit   takes one credit before calling the model, in a
--                     single statement, so two requests at once can never
--                     spend the same credit. Returns the new balance, or
--                     -1 when there was nothing to spend.
--   refund_ai_credit  gives that credit back when the call fails or the
--                     model declines. Returns the new balance.
--
-- Only the service role (the Edge Function) may call them; nobody can
-- change a balance through the API. Nothing about the request itself is
-- stored: no prompt, no output, no log table.
--
-- Run in the Supabase Dashboard → SQL Editor after 011. Safe to re-run.

create or replace function public.spend_ai_credit(p_user_id uuid)
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_balance integer;
begin
  update public.ai_credit_balances
  set balance = balance - 1,
      updated_at = now()
  where user_id = p_user_id and balance > 0
  returning balance into v_balance;

  if not found then
    return -1;
  end if;
  return v_balance;
end;
$$;

create or replace function public.refund_ai_credit(p_user_id uuid)
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_balance integer;
begin
  insert into public.ai_credit_balances (user_id, balance)
  values (p_user_id, 1)
  on conflict (user_id) do update
    set balance = public.ai_credit_balances.balance + 1,
        updated_at = now()
  returning balance into v_balance;
  return v_balance;
end;
$$;

-- Functions are executable by PUBLIC by default; only the Edge Function
-- may call these.
revoke all on function public.spend_ai_credit(uuid) from public, anon, authenticated;
revoke all on function public.refund_ai_credit(uuid) from public, anon, authenticated;
grant execute on function public.spend_ai_credit(uuid) to service_role;
grant execute on function public.refund_ai_credit(uuid) to service_role;
