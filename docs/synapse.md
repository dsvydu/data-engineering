# Azure Synapse Analytics - Guide

Original synthetic samples only.

## Components
Dedicated SQL pool (MPP warehouse), serverless SQL pool (query lake files), Spark pools, Synapse Pipelines (ADF-based), ADLS Gen2 storage, Power BI integration. For new builds evaluate Microsoft Fabric migration path.

## Dedicated SQL pool design
- Distribution: HASH on large fact join key, REPLICATE small dimensions (<~2GB), ROUND_ROBIN staging only.
- Index: clustered columnstore for large facts, heap/clustered index for staging/small tables.
- Partition large facts by date; maintain statistics; avoid oversized VARCHAR, use smallest types.
- Workload management: resource classes, workload groups/isolation, pause/resume off-hours, scale DWUs for load vs query.
- Loading: COPY INTO from ADLS Parquet, staged batches, idempotent partition switch/merge.

## Serverless SQL pool
- Query Parquet/Delta/CSV in lake with OPENROWSET/external tables; partition pruning via filepath filters; CETAS to materialize Gold.
- Control cost: scan only needed columns/partitions, Parquet over CSV, views with explicit schema.

## Spark pools
- Autoscale, auto-pause, Delta Lake, notebook/job separation, library versioning, Spark config tuned per workload.

## Security and ops
- Managed identity to ADLS/Key Vault, Entra ID auth, RLS/CLS, dynamic data masking, private endpoints, firewall, auditing, Purview lineage.
- CI/CD via ARM/Bicep + Synapse workspace Git, environment parameterization.

## Synthetic example
```sql
CREATE TABLE gold.fact_sales WITH (DISTRIBUTION = HASH(customer_id), CLUSTERED COLUMNSTORE INDEX) AS
SELECT order_id, customer_id, order_date, amount FROM silver.orders;
```

## Anti-patterns
ROUND_ROBIN large facts, row-by-row inserts, no statistics maintenance, always-on max DWU, secrets in linked services.
