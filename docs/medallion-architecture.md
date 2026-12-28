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
