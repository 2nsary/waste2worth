-- =====================================================================
-- 06_recipes.sql : "Ask the Chef" chatbot – recipe knowledge base + search
-- Data: Hugging Face dataset tamako1912sjtu/retrieval-cook-50k (food.com recipes),
--       most popular recipes loaded by database/recipes/load_*.sql
-- =====================================================================

create table if not exists recipe (
    recipe_id         bigint primary key,
    name              text not null,
    description       text,
    minutes           integer check (minutes >= 0),
    ingredients       text[] not null,
    steps             text[] not null default '{}',
    tags              text[] not null default '{}',
    n_ingredients     smallint,
    rating_avg        numeric(3,2),
    rating_count      integer,
    popularity_score  numeric
);
create index if not exists idx_recipe_ingredients on recipe using gin (ingredients);

alter table recipe enable row level security;
drop policy if exists recipe_read on recipe;
create policy recipe_read on recipe for select to authenticated using (true);
drop policy if exists recipe_admin on recipe;
create policy recipe_admin on recipe for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- Ingredients almost every kitchen has: never counted as "missing"
create or replace function public.is_pantry_staple(p text)
returns boolean language sql immutable as $$
  select p ~* '^(.* )?(salt|pepper|salt and pepper|water|oil|cooking spray|ice|ice cubes|sugar|flour|butter|margarine|baking soda|baking powder|vanilla|vanilla extract|garlic powder|onion powder|dried oregano|dried basil|dried thyme|paprika|ground cinnamon|cinnamon)$'
     and p !~* '(bell|jalapeno|chili|chile|cayenne|red pepper|green pepper|ice cream)'
$$;

-- ---------------------------------------------------------------------
-- suggest_recipes(['egg','tomato','cheese'])
--   matched  = recipe ingredients the user has (word match: egg -> eggs, tomato -> tomatoes)
--   missing  = what the user still needs (pantry staples ignored)
--   score    = uses many of the user's items, needs few extra items, popular & well rated
-- ---------------------------------------------------------------------
create or replace function public.suggest_recipes(p_have text[], p_limit int default 8, p_max_minutes int default null)
returns table (recipe_id bigint, name text, minutes int, n_ingredients smallint, rating_avg numeric, rating_count int,
               matched text[], missing text[], match_pct numeric, score numeric)
language sql stable security invoker as $$
  with have as (
    select distinct lower(trim(h)) as h from unnest(p_have) h where length(trim(h)) > 1
  ),
  hits as (
    select r.recipe_id, ing, have.h
    from recipe r
    cross join lateral unnest(r.ingredients) ing
    join have on ing ~* ('\m' || have.h || '(s|es)?\M')
    where (p_max_minutes is null or r.minutes <= p_max_minutes)
  ),
  agg as (
    select recipe_id, array_agg(distinct ing) as matched, count(distinct ing) as n_match, count(distinct h) as n_cover
    from hits group by recipe_id
  )
  select r.recipe_id, r.name, r.minutes, r.n_ingredients, r.rating_avg, r.rating_count,
         a.matched,
         array(select i from unnest(r.ingredients) i where not i = any(a.matched) and not public.is_pantry_staple(i)) as missing,
         round(100.0 * a.n_match / greatest(1, (select count(*) from unnest(r.ingredients) i where not public.is_pantry_staple(i) or i = any(a.matched))), 0) as match_pct,
         round((a.n_cover * 3.0
               + 0.03 * (100.0 * a.n_match / greatest(1, r.n_ingredients))
               - 1.0 * (select count(*) from unnest(r.ingredients) i where not i = any(a.matched) and not public.is_pantry_staple(i))
               + 0.4 * coalesce(r.rating_avg, 0)
               + 0.3 * ln(1 + coalesce(r.rating_count, 0)))::numeric, 2) as score
  from agg a join recipe r using (recipe_id)
  order by score desc, r.rating_count desc nulls last
  limit greatest(1, least(p_limit, 20));
$$;
