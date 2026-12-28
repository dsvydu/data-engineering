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

## Architecture data flow

```mermaid
flowchart LR
  S[Sources: DB, API, files] --> P[Synapse Pipelines / ADF]
  P --> B[(Bronze: ADLS Gen2 Parquet/Delta)]
  B --> SP[Spark pools / serverless SQL]
  SP --> SV[(Silver: conformed tables)]
  SV --> D[Dedicated SQL pool]
  D --> G[(Gold: star schema)]
  G --> BI[Power BI]
  B -.->|OPENROWSET| SV
```

**Components:** Pipelines ingest to Bronze in ADLS Gen2. Spark pools and serverless SQL clean/conform to Silver; the dedicated SQL pool (HASH-distributed, columnstore) serves Gold star schema to Power BI. Managed identity, private endpoints, and Purview provide security/lineage.

## Artifacts

| Artifact | Description | Location | Owner | Lifecycle |
|---|---|---|---|---|
| Ingest pipelines | Metadata-driven copy, watermark | Synapse workspace / Git | Data Engineering | CI/CD dev-test-prod, versioned |
| Spark notebooks | Silver transforms | Workspace notebooks / Git | Data Engineering | Code review, scheduled jobs |
| Dedicated SQL objects | Gold facts/dims, stored procs | Dedicated SQL pool | Analytics Engineering | Migrations, pause off-hours |
| Serverless views | Lake exploration, CETAS | Serverless SQL pool | Data Engineering | Reviewed, cost-monitored |
| Power BI datasets/reports | Gold consumption | Power BI workspace | BI team | Certified, refresh SLA |
