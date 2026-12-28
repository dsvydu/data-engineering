# dbt - Guide

Original synthetic samples only.

## Model layers
- staging (stg_): 1:1 source, rename/cast only, views.
- intermediate (int_): joins, dedupe, business logic building blocks.
- marts: fact/dim star schema, tables/incremental, documented and tested.
Sources declared in YAML with freshness; seeds for small reference data only; snapshots for SCD Type 2.

## Best practices
- ref() and source() everywhere; no hard-coded table names; DAG stays acyclic and readable.
- Materializations: view staging, table marts, incremental (merge/delete+insert) large facts with unique_key and watermark, ephemeral sparingly.
- Tests: unique, not_null, accepted_values, relationships on every mart key; singular tests for reconciliation/business rules; source freshness.
- Documentation: model/column descriptions, exposures for BI, contracts for public models.
- Macros/packages: reuse logic, pin package versions, lint with sqlfluff, format consistently.
- Environments: dev schemas per developer, CI slim builds (state selection), prod jobs with artifacts, deferral.
- Performance: partition/cluster config per adapter, incremental predicates prune, avoid SELECT *, monitor run times.
- Semantic layer/metrics defined once where supported.

## Synthetic example
```sql
-- models/marts/fact_orders.sql
{{ config(materialized='incremental', unique_key='order_id') }}
select order_id, customer_id, order_date, status, amount
from {{ ref('stg_orders') }}
{% if is_incremental() %} where order_date > (select max(order_date) from {{ this }}) {% endif %}
```

## Anti-patterns
Logic in staging, no tests on keys, hard-coded databases, giant models, seeds for transactional data.

## Architecture data flow

```mermaid
flowchart LR
  S[Sources declared in YAML] --> B[(Bronze raw tables)]
  B --> ST[staging stg_ views]
  ST --> INT[intermediate int_ models]
  INT --> M[marts fact/dim]
  M --> G[(Gold)]
  G --> BI[BI exposures]
  T[dbt tests + freshness] -.-> ST
  T -.-> M
```

**Components:** Ingestion (outside dbt) lands Bronze; dbt staging renames/casts 1:1, intermediate joins/dedupes (Silver logic), marts publish Gold fact/dim. Tests/freshness gate each layer; exposures document BI consumers.

## Artifacts

| Artifact | Description | Location | Owner | Lifecycle |
|---|---|---|---|---|
| Models | stg/int/mart SQL | models/ in Git | Analytics Engineering | PR review, slim CI |
| Sources/seeds/snapshots | Declarations, reference, SCD2 | models/, seeds/, snapshots/ | Analytics Engineering | Versioned |
| Tests | Generic + singular | schema YAML, tests/ | Analytics Engineering | Run in CI/prod job |
| Macros/packages | Reused logic | macros/, packages.yml | Data Platform | Pinned versions |
| Docs/exposures | Lineage, BI consumers | dbt docs site | Analytics Engineering | Published per release |
| Jobs | dbt build schedule | dbt Cloud/orchestrator | Data Engineering | Monitored, artifacts retained |
