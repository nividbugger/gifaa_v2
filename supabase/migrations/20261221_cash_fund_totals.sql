-- Aggregate-only totals for public registry pages. Returns the sum per fund without
-- exposing contributor names or messages, so it works even if contribution rows are owner-only.
create or replace function public.get_cash_fund_totals(fund_ids uuid[])
returns table (cash_fund_id uuid, total_raised numeric)
language sql
security definer
set search_path = public
stable
as $$
  select c.cash_fund_id, coalesce(sum(c.amount), 0)::numeric as total_raised
  from public.contributions c
  where c.cash_fund_id = any(fund_ids)
  group by c.cash_fund_id;
$$;

grant execute on function public.get_cash_fund_totals(uuid[]) to anon, authenticated;
