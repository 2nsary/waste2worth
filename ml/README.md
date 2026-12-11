# AI Models

Notebook: **[`waste2worth_models.ipynb`](waste2worth_models.ipynb)** (already executed, so all outputs and charts are visible on GitHub).

Dataset: Kaggle *AI-Powered Food Waste Management Dataset v1* – `data/food_waste_dataset.csv` (8,000 rows, 16 columns), described in `data/data_dictionary.csv`.

## Results (20% held-out test set)

| Model | Purpose | Best algorithm | Result | Target | Met |
|---|---|---|---|---|---|
| Waste-level classifier (Low/Medium/High) | FR 2 – identify high-waste-risk stock | XGBoost | **89.4% accuracy**, macro-F1 0.868, 5-fold CV 89.4% | ≥ 80% (Objective 2) | ✅ |
| Daily demand forecaster | FR 2 – forecast demand | XGBoost | **12.8% MAPE**, R² 0.837 | ≤ 20% error (Objective 4) | ✅ |

Compared algorithms: Logistic/Linear Regression, Decision Tree, Random Forest, XGBoost. Full tables are in `results/metrics.json`.

Explainability (NFR 6): permutation feature importance per model:
- Waste level is driven mostly by **remaining stock**, then shelf life and units sold.
- Demand is driven mostly by **business type**, then weather and promotion.

## Leakage control
`Waste_Quantity`, `Waste_Reason` and `Donation_Made` describe the outcome, so they are never inputs. The forecaster only uses information known before the day starts (no `Units_Sold`).

## Files
- `results/`: charts for the report (EDA, model comparison, confusion matrix, predicted vs actual, feature importance) + `metrics.json`
- `models/`: trained pipelines (`joblib`), ready to load for predictions
- `reference/`: the original Kaggle notebook used as a starting point

Re-run: `pip install pandas scikit-learn xgboost seaborn jupyter` → `jupyter nbconvert --execute --inplace waste2worth_models.ipynb`
