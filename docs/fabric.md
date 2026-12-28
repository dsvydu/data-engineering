# Microsoft Fabric - Data Engineering Guide

Original synthetic samples only. Not employer/client code or data.

## When to use
Unified analytics on OneLake: Lakehouse (Delta/Parquet, Spark), Warehouse (T-SQL), Data Factory pipelines/Dataflows Gen2, Eventstream/Eventhouse (real-time), Power BI Direct Lake semantic models, Data Activator alerts.

## Reference design
Sources -> Data Factory copy/Dataflow Gen2 -> Bronze Lakehouse (Files/Tables, partitioned by ingest date) -> Silver (Spark notebooks or Warehouse SQL, conformed/deduped) -> Gold (star schema) -> Direct Lake semantic model / Warehouse SQL endpoint.

## Lakehouse vs Warehouse
- Lakehouse: Spark/PySpark, Delta, data science, semi-structured, file flexibility.
- Warehouse: T-SQL-first teams, stored procedures, multi-table transactions, familiar SQL security.
- Both share OneLake; use shortcuts instead of copying data between workspaces/domains.

## Best practices
- Workspace strategy: separate dev/test/prod workspaces, deployment pipelines, Git integration; domain workspaces for data mesh.
- Capacity: size F-SKU for peak + smoothing, monitor Capacity Metrics app, throttle/batch heavy jobs off-peak, pause non-prod where applicable.
- OneLake shortcuts for external ADLS/S3/GCS; avoid duplicate copies; govern shortcut permissions separately.
- Delta maintenance: OPTIMIZE/V-Order for Direct Lake, VACUUM with retention, partition by date, avoid small files (target ~128MB-1GB files).
- Ingestion: incremental copy with watermark, CDC where available, idempotent merge (Delta MERGE), quarantine bad rows.
- Security: Entra ID, workspace roles + item permissions, OneLake data access roles, RLS/CLS/OLS in semantic model/Warehouse, sensitivity labels, Purview lineage.
- CI/CD: Git-connected workspaces, deployment pipelines, parameterized connections, variable libraries; test in lower capacity.
- Observability: pipeline/notebook run history, control totals table, freshness checks, alerts via Data Activator/Teams.

## Synthetic example (PySpark)
```python
df = spark.read.format('delta').load('Tables/bronze_orders')
silver = df.dropDuplicates(['order_id']).filter('order_id IS NOT NULL')
silver.write.format('delta').mode('overwrite').saveAsTable('silver_orders')
```

## Anti-patterns
Single workspace for everything, copying data instead of shortcuts, DirectQuery over unoptimized tables, no capacity monitoring, secrets in notebooks.
