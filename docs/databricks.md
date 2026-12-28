# Databricks - Guide

Original synthetic samples only.

## Platform
Lakehouse on Delta Lake, Unity Catalog governance, Workflows/Jobs, Delta Live Tables / Lakeflow Declarative Pipelines, SQL Warehouses, MLflow, Auto Loader, Structured Streaming.

## Best practices
- Unity Catalog: catalog.schema.table three-level namespace, external locations + storage credentials, grants to groups/service principals, row filters/column masks, lineage.
- Compute: job clusters for production (not all-purpose), cluster policies, Photon, autoscaling, spot with fallback, serverless SQL warehouses auto-stop.
- Delta: OPTIMIZE + Z-ORDER/liquid clustering on filter keys, VACUUM retention, partition only large tables by date, schema evolution controlled, time travel for audit/rollback.
- Ingestion: Auto Loader (cloudFiles) with schema inference/evolution and rescue column, CDC with applyChanges/SCD, idempotent MERGE.
- Pipelines: DLT expectations for quality gates/quarantine, or Workflows tasks with retries/alerts; parameterized notebooks/jobs, Git folders + Asset Bundles CI/CD.
- Performance: broadcast small dims, AQE, cache sparingly, avoid UDFs, file sizing via optimizeWrite/autoCompact.
- Security: secret scopes/Key Vault, private link, IP access lists, audit logs, no DBFS root for data.
- Cost: tag clusters/jobs, DBU budgets/alerts, right-size, job compute over all-purpose.

## Synthetic example
```python
(spark.readStream.format('cloudFiles')
  .option('cloudFiles.format', 'json')
  .load('/Volumes/main/bronze/landing/orders')
  .writeStream.format('delta')
  .option('checkpointLocation', '/Volumes/main/bronze/checkpoints/orders')
  .toTable('main.bronze.orders'))
```

## Anti-patterns
All-purpose clusters for prod jobs, DBFS root storage, no Unity Catalog, tiny files, secrets in notebooks.
