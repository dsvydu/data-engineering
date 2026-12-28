# Azure Data Factory (ADF) - Guide

Original synthetic samples only. ADF also underlies Fabric Data Factory / Synapse Pipelines.

## Building blocks
Linked services, datasets, pipelines/activities (Copy, Data Flow, Lookup, ForEach, If, Execute Pipeline, Web, Stored Procedure, Databricks/Spark), triggers (schedule/tumbling window/event), integration runtimes (Azure, self-hosted, Azure-SSIS), parameters/variables, global parameters.

## Best practices
- Metadata-driven: control table of sources/watermarks, generic parameterized pipeline, ForEach with controlled parallelism; avoid one pipeline per table copy-pasted.
- Incremental: watermark/CDC/change tracking, overlap window, idempotent sink merge, handle deletes and late data, backfill by window parameters.
- Integration runtime: self-hosted for on-prem/private, managed VNet/private endpoints, scale SHIR nodes, monitor CPU/memory.
- Security: managed identity first, Key Vault linked service for secrets, no credentials in pipeline JSON, RBAC least privilege, Purview lineage.
- Reliability: retries with backoff, timeouts, fault tolerance/skip incompatible rows to quarantine, dependency conditions (success/failure), alerts via Azure Monitor/Log Analytics.
- Performance/cost: Copy DIU tuning, parallel copies, partition by date, Parquet/Delta sink, Data Flow cluster size/TTL reuse, debug sessions off in prod.
- CI/CD: Git mode, ARM/Bicep deployment, environment parameterization of linked services, trigger stop/start during deploy, validation in CI.
- Observability: run/activity logs to Log Analytics, control totals, failure notifications with run ID.

## Synthetic pattern
Lookup watermark -> Copy source WHERE updated_at > watermark AND updated_at <= window_end to Bronze (Parquet, ingest_date partition) -> Stored procedure/notebook MERGE to Silver -> update watermark only on success -> reconciliation check activity.

## Anti-patterns
Hard-coded dates/connections, full reload daily, watermark updated before success, secrets in parameters, unbounded ForEach parallelism.

## Architecture data flow

```mermaid
flowchart LR
  S[Sources on-prem/cloud] --> IR[Integration Runtime]
  IR --> CP[ADF Copy / Data Flow]
  CP --> B[(Bronze ADLS Gen2)]
  B --> NB[Databricks/Spark/SQL activity]
  NB --> SV[(Silver)]
  SV --> G[(Gold warehouse/lakehouse)]
  G --> BI[Power BI]
  CT[Control table watermarks] -.-> CP
```

**Components:** Self-hosted/Azure IR connects sources; metadata-driven Copy/Data Flow lands Bronze partitioned by ingest date. Notebook/SQL activities build Silver/Gold. Control table drives incremental windows; watermark updates only on success, with retries/alerts.

## Artifacts

| Artifact | Description | Location | Owner | Lifecycle |
|---|---|---|---|---|
| Pipelines/activities | Ingest/orchestration | ADF factory / Git | Data Engineering | ARM/Bicep CI/CD |
| Linked services/datasets | Connections/schemas | ADF factory | Data Platform | Parameterized per env |
| Triggers | Schedule/event/tumbling | ADF factory | Data Engineering | Stop/start on deploy |
| Integration runtimes | Connectivity compute | Azure/on-prem | Data Platform | Patched, scaled, monitored |
| Control tables | Watermarks/config | Azure SQL | Data Engineering | Audited changes |
| Dashboards | Gold consumption | Power BI | BI team | Certified |
