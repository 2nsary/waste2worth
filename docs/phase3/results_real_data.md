# Results – Validation of the demand forecaster on real data

*(ready to paste into the Phase 3 report, Results chapter)*

## Why a second dataset?
The Kaggle *AI-Powered Food Waste Management* dataset used in Phase 2 is synthetic. It was enough to design and compare the models, but synthetic data cannot prove that the forecaster works on real customer behaviour. We therefore validated the demand forecaster on the **Genpact Food Demand Forecasting** dataset: real weekly orders from a meal-delivery company, released for the Genpact × Analytics Vidhya machine-learning hackathon. The Phase 2 dataset is still used for the waste-level classifier.

| Property | Value |
|---|---|
| Records | 456,548 weekly orders |
| Period | 145 weeks |
| Locations | 77 fulfilment centres (3 types, 8 regions) |
| Products | 51 meals in 14 categories and 4 cuisines |
| Inputs | checkout & base price, e-mail promotion, homepage featuring, centre and meal information |

## Method
- **Features:** order history of the previous 1–4 weeks, 2/4/8-week moving averages, an exponentially weighted average, the discount and the week-to-week price change, the price compared with other centres, promotion and featuring flags (this week and last week), week of year, and centre/meal attributes. Every history feature is shifted by one week, so the model never sees future data.
- **Time-based split:** we trained on weeks 1–135 and tested on the **last 10 weeks (136–145)**, which simulates real use.
- **Compared approaches:**
  - two business baselines: *same as last week* and a 4-week moving average
  - Linear Regression, Random Forest and XGBoost
- **Metrics:**
  - WAPE (total absolute error ÷ total demand), at item level and at planning level (centre × category × week)
  - R²
  - Over-preparation (forecast above real demand, which becomes potential waste) and shortage (forecast below real demand)

## Results (test weeks 136–145)

| Model | Item WAPE | Planning WAPE | R² | Over-prepared | Shortage |
|---|---|---|---|---|---|
| Same as last week | 34.8% | 22.6% | 0.76 | 18.1% | 16.7% |
| Moving average (4 weeks) | 35.9% | 24.0% | 0.66 | 20.1% | 15.8% |
| Linear Regression | 35.7% | 23.2% | 0.78 | 19.2% | 16.5% |
| Random Forest | 29.9% | 19.2% | 0.75 | 16.5% | 13.4% |
| **XGBoost** | **29.6%** | **19.2%** | **0.82** | **12.2%** | 17.4% |

## Discussion
- **Objective 4 (forecast error ≤ 20%) is met** at the level where kitchens plan purchasing: XGBoost reaches 19.2% WAPE per centre, food category and week, against 22.6% for the common "same as last week" practice. The error for a single meal in a single centre and week is higher (29.6%) because weekly orders for one meal are very noisy. XGBoost still beats every baseline at that level too.
- **Objective 1 (reduce food waste by 20–30%) is supported by the evidence.** If a kitchen prepares the XGBoost forecast instead of last week's quantity, over-preparation falls from 18.1% to 12.2% of demand. That is **32.6% less potential food waste**, while shortages stay almost the same (17.4% vs 16.7%).
- **Explainability (NFR 6):** the most important inputs are recent order history (the weighted average and last week's orders), **e-mail promotions**, price changes and homepage featuring. This confirms that promotions and discounts move demand, which supports the smart-discount feature (FR 4).
- **Limitations:**
  - The data comes from one delivery company and is weekly. Daily forecasting for individual Egyptian restaurants should be confirmed in a pilot with real branch data collected through Waste2Worth.
  - The waste estimate assumes that everything prepared above demand becomes waste, before discounts and donations recover part of it.

Notebook: `ml/waste2worth_genpact_real_data.ipynb` · Charts: `ml/results/genpact/`
