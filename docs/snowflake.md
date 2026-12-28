# Snowflake - Guide

Original synthetic samples only.

## Architecture
Storage/compute separation, virtual warehouses per workload, micro-partitions, result/data cache, Snowpipe/streaming ingestion, Streams + Tasks for CDC/ELT, Dynamic Tables, Snowpark, data sharing/marketplace, Horizon governance/catalog.

## Best practices
- Warehouses: right-size (scale up for complex, multi-cluster scale out for concurrency), auto-suspend 60s, auto-resume, resource monitors with quotas/alerts, separate ETL/BI/adhoc.
- Modeling: star schema marts, clustering keys on large tables filtered by date/key (check clustering depth), avoid over-clustering small tables.
- Loading: COPY INTO from stage (Parquet), Snowpipe auto-ingest, validate files, idempotent MERGE, Streams for change capture with offset care.
- Semi-structured: VARIANT for JSON with flatten/schema-on-read in Bronze, typed columns in Silver.
- Security: RBAC role hierarchy (functional vs access roles), future grants, masking policies, row access policies, network policies/private link, key-pair/OAuth auth, no ACCOUNTADMIN for apps.
- Data protection: Time Travel retention by layer, Fail-safe awareness, zero-copy cloning for dev/test, replication/failover for DR.
- Cost: query history/tagging, warehouse metering, prune scans, result cache reuse, avoid SELECT *, suspend idle warehouses.
- Governance: object tagging, classification, access history, data sharing with secure views.

## Synthetic example
```sql
create or replace table gold.fact_orders cluster by (order_date) as
select order_id, customer_id, order_date, status, amount from silver.orders;
merge into silver.orders t using staging.orders s on t.order_id = s.order_id
when matched then update set status = s.status, amount = s.amount
when not matched then insert values (s.order_id, s.customer_id, s.order_date, s.status, s.amount);
```

## Anti-patterns
One warehouse for all workloads, ACCOUNTADMIN pipelines, clustering every table, no resource monitors.

## Architecture data flow

```mermaid
flowchart LR
  S[Sources: files, apps, CDC] --> SP[Snowpipe / COPY INTO stage]
  SP --> B[(Bronze tables VARIANT)]
  B --> ST[Streams + Tasks / Dynamic Tables]
  ST --> SV[(Silver typed tables)]
  SV --> G[(Gold star schema clustered)]
  G --> BI[BI tools]
  G --> SH[Secure data sharing]
```

**Components:** Snowpipe/COPY loads Bronze (VARIANT for JSON). Streams+Tasks or Dynamic Tables incrementally build Silver; Gold is clustered for BI pruning. Separate virtual warehouses isolate ETL/BI; RBAC, masking, and row access policies govern access.

## Artifacts

| Artifact | Description | Location | Owner | Lifecycle |
|---|---|---|---|---|
| Stages/pipes | Ingest definitions | Snowflake account, Git DDL | Data Engineering | IaC/migrations |
| Tables/views | Bronze/Silver/Gold | Databases/schemas | Analytics Engineering | dbt/migrations, Time Travel |
| Streams/Tasks/Dynamic Tables | CDC/ELT automation | Snowflake schemas | Data Engineering | Monitored, suspended in dev |
| Warehouses/resource monitors | Compute + quotas | Account level | Data Platform | Auto-suspend, alerts |
| Roles/policies | RBAC, masking, row access | Account level | Data Platform/Security | Reviewed quarterly |
| Dashboards/shares | BI and sharing | BI tool / Snowflake sharing | BI team | Certified |
