# Data Engineering Portfolio

Original synthetic-data samples by S. Vydyanadham Draksharam. Not employer/client code, data, or credentials.

## Focus
Microsoft Fabric, Azure Synapse, Azure Data Factory (ADF), Databricks/PySpark, dbt, Snowflake, medallion architecture, ETL/ELT, data quality, reconciliation.

## Reference architecture
Sources (DB/API/files/stream) -> Bronze (raw, immutable, partitioned by ingest date) -> Silver (cleaned, conformed, deduplicated, SCD) -> Gold (star schema / aggregates) -> BI, ML, reverse ETL.

## Pipeline design checklist
- Define grain, business key, watermark, late-data and delete handling before coding.
- Idempotent loads: merge/upsert, deterministic keys, replay-safe partitions.
- Schema contract: versioned, backward-compatible changes, quarantine on drift.
- Incremental + periodic full reconciliation; control totals per run.
- Parameterize environment, secrets in Key Vault/managed identity, never in code.
- Observability: run logs, rows read/written/rejected, freshness SLA, alerts.
- Cost/performance: partition/prune, file sizing/compaction, cluster/warehouse auto-suspend, avoid SELECT *.
- Testing: unit transforms, dbt tests, data-quality gates in CI/CD.

## Contents
- `best-practices.md` - engineering standards and anti-patterns
- `scripts/elt_example.sql` - Bronze-to-Silver merge + Gold aggregate
- `scripts/pipeline_checks.py` - synthetic quality checks (stdlib)
- `checks/validation-rules.md` - validation catalog

## Related
See medallion-data-pipeline, data-architect, and data-reconciliation repos under dsvydu.

## Technology guides
- [Microsoft Fabric](docs/fabric.md)
- [Azure Synapse](docs/synapse.md)
- [Databricks](docs/databricks.md)
- [PySpark](docs/pyspark.md)
- [dbt](docs/dbt.md)
- [Snowflake](docs/snowflake.md)
- [Azure Data Factory (ADF)](docs/adf.md)
- [Medallion Architecture Implementation Guide](docs/medallion-architecture.md)
- [Google Cloud (GCP)](docs/gcp.md)
