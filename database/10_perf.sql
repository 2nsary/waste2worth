-- 10_perf.sql : performance fix found in testing (TC-NFR4-01).
-- v_inventory_ai: the demand and sales steps are now MATERIALIZED so the
-- decision-tree expression is computed once per batch instead of being
-- copied into every place that uses it (2.6 s → see testing/README.md).
create or replace view v_inventory_ai with (security_invoker = on) as
with base as (
  select s.*,
         public.business_type_for(o.type) as business,
         greatest(s.expiry_date - current_date, 0) + 1 as selling_days,
         (s.expiry_date - s.received_date) as shelf_life,
         public.category_storage_temp(s.category) as temp,
         case when exists (select 1 from price_discount p where p.inventory_id = s.inventory_id and p.status = 'approved')
              then 'Yes' else 'No' end as promo,
         (select count(*) from food_item f2 join food_category c2 using (category_id) where c2.name = s.category) as items_in_category
  from v_inventory_status s
  join branch b on b.branch_id = s.branch_id
  join organization o on o.org_id = b.org_id
  where s.quantity > 0 and s.expiry_date >= current_date
), demand as materialized (
  select base.*,
         public.ml_daily_demand(business, category, null, shelf_life, temp, promo, 'Sunny',
                                extract(month from current_date)::int, (extract(isodow from current_date)::int - 1))
           / greatest(items_in_category, 1) as item_daily_demand
  from base
), sales as materialized (
  select demand.*, least(quantity, round(item_daily_demand * selling_days, 1)) as expected_sold
  from demand
)
select sales.inventory_id, sales.branch_id, sales.food_item, sales.category, sales.quantity, sales.unit, sales.expiry_date,
       sales.days_to_expiry, round(sales.item_daily_demand, 1) as predicted_daily_demand, sales.expected_sold,
       round(sales.quantity - sales.expected_sold, 1) as expected_leftover,
       r.level as ai_waste_risk, r.p_high as ai_high_probability
from sales
cross join lateral public.ml_waste_level(
  business, category, quantity, expected_sold, quantity - expected_sold, shelf_life, temp,
  round(item_daily_demand * selling_days, 1), promo, 'Sunny',
  extract(month from current_date)::int, (extract(isodow from current_date)::int - 1)) r;
