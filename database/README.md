# Database – Supabase (PostgreSQL)

Project: `waste2worth` (region Europe), dashboard: https://supabase.com/dashboard/project/uhsdhkudjhllpaybyaoj

Run the scripts in order in the Supabase **SQL Editor**:

| File | What it does |
|---|---|
| `01_schema.sql` | 25 tables from the Phase 2 relational schema, PK/FK and validation checks (NFR 3) |
| `02_security.sql` | Roles, sign-up trigger (creates `app_user` from Supabase Auth), Row Level Security policies (NFR 2) |
| `03_views.sql` | Derived attributes (days to expiry, discounted price, total waste, CO₂), dashboard views, and functions: `suggest_discounts()` (FR 4), `detect_waste_spikes()` (FR 3), `match_charities(donation_id)` (FR 5) |
| `05_app_support.sql` | Workflow triggers (allocation → delivery, delivery status sync, waste-spike notifications), driver/charity policies |
| `06_recipes.sql` + `recipes/load_*.sql` | "Ask the Chef" chatbot: `recipe` table (12,000 most popular food.com recipes from Hugging Face *retrieval-cook-50k*) and `suggest_recipes(ingredients)` search |
| `04_seed.sql` | Demo data: 5 organizations, 7 branches, 6 charities, ~1,400 inventory batches, ~500 waste records, donations, deliveries, forecasts |

Current status: all 4 scripts executed on the live project ✅ (25 tables, 1,386 inventory rows, 497 waste records, 55 donations, 53 deliveries, 1,188 forecasts).

## Changes vs. the Phase 2 design
- Passwords are stored by Supabase Auth, not in `app_user`.
- Added: branch/charity coordinates (matching & routing), `unit_price` on inventory (discounts), `needed_categories` + `beneficiary_capacity` on charities (matching), `actual_quantity` on forecasts (error rate), `food_safety_check` and `notification` tables, `co2_factor_kg` per category (carbon report).
