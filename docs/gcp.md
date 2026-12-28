# Google Cloud (GCP) Data Engineering - Guide

Original synthetic samples only. Framing: approximately 8 months of GCP learning/hands-on study alongside deeper Azure/Fabric/Databricks/Snowflake experience; examples are learning samples, not employer/client code.

## Services
- **BigQuery:** serverless warehouse, partitioned/clustered tables, slots/on-demand, BI Engine, scheduled queries, Dataform/dbt.
- **Dataflow:** Apache Beam batch/streaming, autoscaling, windowing/watermarks.
- **Dataproc:** managed Spark/Hadoop, ephemeral clusters, Dataproc Serverless.
- **Cloud Composer:** managed Airflow orchestration, DAGs, sensors/operators.
- **Pub/Sub:** messaging/streaming ingest, subscriptions, dead-letter topics, schema registry.
- **Cloud Storage (GCS):** Bronze landing, lifecycle/retention, uniform bucket-level access.
- Also: Datastream CDC, Data Catalog/Dataplex governance, IAM, VPC-SC, Cloud Monitoring/Logging, Looker/Looker Studio BI.

## Best practices
- BigQuery: partition by date, cluster on filter keys, avoid SELECT *, estimate bytes scanned, slots/reservations for predictable cost, authorized views/row-level security/policy tags.
- Ingestion: Pub/Sub + Dataflow streaming with dead-letter handling, idempotent MERGE into BigQuery, schema evolution controlled.
- Orchestration: Composer DAGs idempotent, retries/backoff, sensors with timeouts, environment sizing, DAG versioning in Git.
- Dataproc: ephemeral clusters, separate storage in GCS, initialization actions minimal, autoscaling, preemptible/spot secondary workers.
- Security: least-privilege IAM service accounts per pipeline, VPC-SC perimeter, CMEK where required, no keys in code (Workload Identity).
- Cost: labels, budgets/alerts, lifecycle rules on GCS, BigQuery slot commitments vs on-demand analysis.

## Architecture data flow

```mermaid
flowchart LR
  S[Sources: apps, DB CDC, files] --> PS[Pub/Sub]
  S --> GCS[(GCS Bronze landing)]
  PS --> DF[Dataflow streaming]
  GCS --> DP[Dataproc Spark batch]
  DF --> B[(BigQuery Bronze)]
  DP --> B
  B --> SV[(BigQuery Silver)]
  SV --> G[(BigQuery Gold)]
  G --> BI[Looker / Looker Studio]
  CO[Cloud Composer DAGs] -.-> DF
  CO -.-> DP
  CO -.-> SV
```

**Components:** Pub/Sub streams events to Dataflow; files land in GCS and are processed by Dataproc Spark. Both write BigQuery Bronze, then SQL/Dataform/dbt builds Silver/Gold for Looker. Composer orchestrates batch/stream jobs, quality checks, and reconciliation.

## Artifacts

| Artifact | Description | Location | Owner | Lifecycle |
|---|---|---|---|---|
| Composer DAGs | Orchestration | Cloud Composer / Git | Data Engineering | CI/CD, versioned |
| Dataflow jobs/templates | Stream/batch Beam pipelines | Dataflow | Data Engineering | Template versioning |
| Dataproc jobs/clusters | Spark batch | Dataproc / GCS jars | Data Engineering | Ephemeral clusters |
| BigQuery datasets/tables/views | Bronze/Silver/Gold | BigQuery projects/datasets | Analytics Engineering | Partition expiration, IAM review |
| Pub/Sub topics/subscriptions | Event ingest | Pub/Sub | Data Platform | Schema, DLQ monitoring |
| GCS buckets | Landing/archive | Cloud Storage | Data Platform | Lifecycle/retention rules |
| Looker dashboards | BI consumption | Looker | BI team | Certified |
