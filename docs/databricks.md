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

## Unity Catalog implementation (step by step)

Synthetic names only. Unity Catalog is the governance layer for tables, volumes, models, and functions across workspaces attached to a regional metastore.

```mermaid
flowchart TB
  AC[Account console - account admin] --> MS[(Metastore per region)]
  MS --> WS1[Workspace dev]
  MS --> WS2[Workspace prod]
  MS --> CAT[Catalog: main / prod]
  CAT --> SCH[Schema: bronze / silver / gold]
  SCH --> TBL[Tables / Views / Volumes / Models]
  SC[Storage credential - managed identity/IAM role] --> EL[External location: ADLS/S3/GCS path]
  EL --> TBL
  IDP[Entra ID / IdP groups + service principals] --> GR[Grants: USE CATALOG/SCHEMA, SELECT, MODIFY]
  GR --> CAT
  GR --> SCH
  GR --> TBL
  TBL --> LIN[Lineage + audit logs]
  LIN --> GOV[Governance: tags, masks, row filters]
```

### Steps
1. **Account setup:** Account admin enables Unity Catalog; create/assign one metastore per region; set default storage (managed) location or use external locations.
2. **Identity:** Sync Entra ID/IdP groups via SCIM; create service principals for jobs; never grant to individuals in prod.
3. **Storage credential:** Create cloud identity (Azure managed identity/access connector, AWS IAM role, GCP service account) with least-privilege bucket/container access; register as storage credential.
4. **External location:** `CREATE EXTERNAL LOCATION bronze_loc URL 'abfss://bronze@<storage>.dfs.core.windows.net/' WITH (STORAGE CREDENTIAL cred);` Grant `READ FILES`/`WRITE FILES` only to pipeline principals.
5. **Catalog/schema design:** Catalog per environment/domain (e.g. `prod`), schemas `bronze/silver/gold`; three-level names `prod.silver.orders`. Bind catalogs to specific workspaces if isolation is needed.
6. **Create objects:** Managed Delta tables (UC-managed storage) or external tables on external locations; volumes for files (`/Volumes/prod/bronze/landing`); views for secure sharing; models/functions registered in UC.
7. **Grants (least privilege):**
```sql
GRANT USE CATALOG ON CATALOG prod TO `data-engineers`;
GRANT USE SCHEMA, SELECT ON SCHEMA prod.gold TO `bi-readers`;
GRANT SELECT, MODIFY ON TABLE prod.silver.orders TO `etl-service-principal`;
GRANT READ FILES ON EXTERNAL LOCATION bronze_loc TO `etl-service-principal`;
```
8. **Fine-grained controls:** Row filters and column masks as SQL functions, tags for PII/classification, `COMMENT ON` for documentation.
9. **Compute:** Use Unity Catalog-enabled access modes (single user/shared) and SQL warehouses; cluster policies enforce UC mode, forbid DBFS root/legacy Hive metastore.
10. **Lineage/audit:** Automatic table/column lineage in Catalog Explorer; system tables/audit logs for access; alert on grant changes.
11. **Migration:** Inventory Hive metastore tables, `SYNC`/upgrade to UC, validate grants/row counts, cut over jobs to three-level names, decommission legacy mounts.
12. **Lifecycle:** Terraform/Asset Bundles for catalogs/grants, PR review for grant changes, quarterly access review, drop/undrop retention awareness.

**Components explained:** Metastore is the regional governance container; catalogs/schemas namespace objects; storage credentials + external locations broker cloud storage access without embedded keys; grants to groups/service principals enforce least privilege; lineage/audit prove who accessed/changed what.
