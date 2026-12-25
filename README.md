# Order Delay Predictor (near real-time, simulated)

Flags e-commerce orders at risk of arriving after their estimated delivery date, using only information available when the order is approved.

Built on Databricks Free Edition with the historical Olist Brazilian e-commerce dataset. "Live" orders are a replay of past orders.

## Architecture

```mermaid
flowchart LR
    A[Olist CSV files] --> B[Bronze] --> C[Silver] --> D[Gold]
    D --> E[dbt models and tests]
    D --> F[ML features]
    F --> G[XGBoost + MLflow]
    F --> H[Replay: JSON files]
    H --> I[Structured Streaming]
    I --> J[Batch scoring]
    G --> J
    J --> K[risk_scores table]
    K --> L[Streamlit dashboard]
```

## Tools
PySpark, Delta Lake, dbt, XGBoost, scikit-learn, MLflow, Spark Structured Streaming, Streamlit, Databricks Apps.

## Data
- 99,441 orders in the source file.
- 96,470 delivered orders with a delivery date were labelled; 6,534 (6.77%) were late.
- **Late** means the delivery date is after the estimated delivery date.
- 96,456 orders with an approval time were used for ML.

## Method
- Time-based split by approval date: 70% train, 15% validation, 15% test.
- Late rate: 7.83% train, 4.34% validation, 4.28% test.
- Seller history uses only deliveries completed before the order was approved.
- Alert threshold chosen on validation data.
- dbt: 2 models and 6 data tests, all passing.

## Results

| Metric | Logistic regression | XGBoost |
|---|---|---|
| Validation PR-AUC | 0.129 | 0.124 |
| Test PR-AUC | 0.074 | 0.095 |
| Test precision | 0.065 | 0.101 |
| Test recall | 0.321 | 0.520 |

The two models were close on validation. XGBoost catches about half of late test orders, but only about 1 in 10 of its alerts is actually late. This is a prototype, not a production system.

## Dashboard
![Dashboard](docs/dashboard.png)

## How to run
1. Upload the Olist CSV files to the volume `workspace.orders.raw`.
2. Run notebooks `00` to `04`.
3. Run `dbt build` on `dbt_orders` as a Databricks dbt task.
4. Run `05_features` and `06_train`.
5. Run `07_replay`, then `08_score`.
6. Deploy the `app` folder with Databricks Apps, add a SQL warehouse resource (`sql-warehouse`) and grant the app read access to `risk_scores`.

## Limitations
- Historical data replayed in batches; Kafka is not used.
- Replay files contain precomputed features.
- Orders without a delivery date are excluded.
- Some training outcomes may not have been known when the validation period began.
- Late rates changed over time.
