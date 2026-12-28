# Medallion Architecture - Implementation Guide

Original synthetic samples only. Applies to Fabric, Databricks, Synapse, Snowflake + dbt.

## Overview
Bronze (raw) -> Silver (clean/conformed) -> Gold (business-ready). Each layer has a contract: grain, keys, schema, quality gates, owner, freshness SLA. Promotion is gated, idempotent, and reconciled.

## Bronze
- Land exactly as received (files/API/CDC/stream), immutable, append-only, partitioned by ingest_date/source.
- Add metadata: _ingested_at, _source, _batch_id, _file_hash, _record_hash.
- Format Delta/Parquet/Iceberg; schema-on-read with contract checks; quarantine schema drift.
- Retention long enough for replay/backfill; PII classified/masked downstream, restricted access.

## Silver
- Clean: trim, cast (DECIMAL money, UTC timestamps), standardize codes via mapping tables, parse nested JSON.
- Dedupe on business key keeping latest by updated_at/sequence; handle CDC inserts/updates/deletes (tombstones), late-arriving data with overlap windows.
- Conform entities across sources (customer/product), surrogate keys, SCD Type 1/2 dimensions with effective dating.
- Quality gates: unique/not-null keys, accepted values, referential integrity, freshness, volume anomaly; quarantine with reason codes.

## Gold
- Star schema facts/dimensions at declared grain, aggregates/data marts, semantic layer metrics defined once.
- Optimize: partition/cluster/Z-order/liquid clustering, compaction, Direct Lake/warehouse caching.
- RLS/CLS, certified datasets, documentation and lineage for consumers.

## Implementation steps
1. Inventory sources, grain, keys, watermark, delete/late-data behavior.
2. Build Bronze ingestion (ADF/Fabric Data Factory, Auto Loader, Snowpipe) metadata-driven and idempotent.
3. Silver transforms in PySpark/SQL/dbt with tests; MERGE/upsert pattern.
4. Gold models + semantic layer; reconcile Silver->Gold totals.
5. Orchestrate with dependencies/retries/alerts; control totals table per run.
6. CI/CD, environments, backfill by partition, DR/replay drill.

## Reconciliation and checks
Row/key counts and amount sums per layer and partition; missing/extra/duplicate keys; attribute diffs; freshness. Fail promotion on unexplained differences. See checks/validation-rules.md and data-reconciliation repo.

## Anti-patterns
Business logic in Bronze, BI directly on Bronze, hand-edits in Gold, full reloads hiding CDC bugs, no quarantine, float money.

## Architecture data flow

```mermaid
flowchart LR
  S[Sources] --> I[Ingest: ADF/Fabric/Auto Loader/Snowpipe]
  I --> B[(Bronze raw immutable)]
  B --> Q{Quality gates}
  Q -->|pass| SV[(Silver clean conformed)]
  Q -->|fail| X[Quarantine]
  SV --> G[(Gold star schema)]
  G --> SM[Semantic model]
  SM --> BI[BI dashboards]
  G --> ML[ML / reverse ETL]
  R[Reconciliation] -.-> B
  R -.-> SV
  R -.-> G
```

**Components:** Ingestion lands raw Bronze with metadata; quality gates promote to Silver or quarantine; Gold star schema feeds semantic model/BI and ML. Reconciliation compares counts/amounts/keys across every layer.

## Artifacts

| Artifact | Description | Location | Owner | Lifecycle |
|---|---|---|---|---|
| Ingest pipelines | Source to Bronze | ADF/Fabric/Databricks | Data Engineering | CI/CD, monitored |
| Bronze/Silver/Gold tables | Layered Delta/warehouse tables | Lakehouse/catalog | Data Platform | Retention, OPTIMIZE/VACUUM |
| Transform notebooks/models | Silver/Gold logic | Git, dbt/PySpark | Analytics Engineering | PR review, tests |
| Quality/recon checks | Gates and reports | checks/, pipeline tasks | Data Engineering | Alerting, evidence retained |
| Semantic models/dashboards | BI consumption | Power BI/BI workspace | BI team | Certified, refresh SLA |
