# Data Engineering Best Practices

Synthetic examples only.

## Ingestion
- Land raw unchanged in Bronze with ingest timestamp, source, batch/run ID, file hash.
- Prefer CDC/incremental with watermark + overlap window; handle deletes/tombstones.
- Validate schema on arrival; quarantine drift, alert, do not break downstream silently.

## Transformation
- Silver: trim/cast, dedupe on business key keeping latest, conform codes, SCD Type 1/2 as documented.
- Gold: star schema, conformed dimensions, measures defined once (semantic layer/dbt metrics).
- Deterministic, idempotent, restartable; partition by event date, cluster/sort by frequent filters.
- DECIMAL for money, UTC timestamps, explicit timezone conversion at presentation.

## Quality and reconciliation
- Gate promotion on checks: uniqueness, not-null keys, accepted values, relationships, freshness, volume anomaly, source-vs-target totals.
- Publish data-quality scorecard; quarantine with reason codes and replay path.

## Operations
- CI/CD with dev/test/prod, code review, automated tests, rollback/backfill runbooks.
- Secrets via managed identity/Key Vault; least-privilege RBAC; audit logs; PII masking/tokenization.
- Monitor cost: right-size compute, auto-suspend, compaction/VACUUM/OPTIMIZE, retention policies.

## Anti-patterns
- SELECT *, float money, silent drops, manual fixes in Gold, one giant notebook, no keys/grain documented, full reloads where incremental is required.
