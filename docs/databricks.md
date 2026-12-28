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

## Architecture data flow

```mermaid
flowchart LR
  S[Sources: files, DB CDC, Kafka] --> AL[Auto Loader / Structured Streaming]
  AL --> B[(Bronze Delta - Unity Catalog)]
  B --> DLT[DLT expectations / Workflows]
  DLT -->|pass| SV[(Silver Delta)]
  DLT -->|fail| X[Quarantine]
  SV --> G[(Gold Delta)]
  G --> WH[SQL Warehouse]
  WH --> BI[BI dashboards]
  G --> ML[MLflow models]
```

**Components:** Auto Loader/streaming ingest to Bronze Delta under Unity Catalog. DLT expectations or Workflow jobs gate promotion to Silver, quarantining failures. Gold serves SQL Warehouse/BI and MLflow. Job clusters, cluster policies, and Asset Bundles manage compute and CI/CD.

## Artifacts

| Artifact | Description | Location | Owner | Lifecycle |
|---|---|---|---|---|
| Workflows/Jobs | Orchestrated tasks, retries/alerts | Databricks workspace / Git | Data Engineering | Asset Bundles CI/CD |
| Notebooks | Ingest/transform code | Git folders | Data Engineering | Code review, job-attached |
| Delta tables | Bronze/Silver/Gold | Unity Catalog catalog.schema | Data Platform | OPTIMIZE/VACUUM, grants |
| DLT pipelines | Declarative ETL + expectations | Workspace | Data Engineering | Versioned, monitored |
| SQL dashboards | Gold consumption | Databricks SQL / BI tool | BI team | Certified, refresh SLA |
| ML models | Trained models, registry | MLflow / Unity Catalog | Data Science | Versioned, promoted stages |
