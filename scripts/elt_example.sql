-- Synthetic Bronze -> Silver -> Gold example. Adapt dialect (Fabric/Synapse/Snowflake/Databricks).
-- Silver: dedupe keeping latest, clean types
CREATE OR REPLACE TABLE silver_orders AS
SELECT order_id, customer_id, CAST(order_date AS DATE) AS order_date,
       UPPER(TRIM(status)) AS status, CAST(amount AS DECIMAL(18,2)) AS amount
FROM (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY ingested_at DESC) AS rn
  FROM bronze_orders WHERE order_id IS NOT NULL
) d WHERE rn = 1;

-- Idempotent merge pattern (pseudo-merge; syntax varies by platform)
-- MERGE INTO silver_orders t USING staged_orders s ON t.order_id = s.order_id
-- WHEN MATCHED THEN UPDATE SET status = s.status, amount = s.amount
-- WHEN NOT MATCHED THEN INSERT (order_id, customer_id, order_date, status, amount)
-- VALUES (s.order_id, s.customer_id, s.order_date, s.status, s.amount);

-- Gold: daily aggregate
CREATE OR REPLACE TABLE gold_daily_sales AS
SELECT order_date, status, COUNT(*) AS orders, COUNT(DISTINCT customer_id) AS customers,
       SUM(amount) AS revenue
FROM silver_orders GROUP BY order_date, status;

-- Control totals for reconciliation
SELECT COUNT(*) AS rows_cnt, COUNT(DISTINCT order_id) AS keys_cnt, SUM(amount) AS amount_sum
FROM silver_orders;
