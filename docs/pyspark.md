# PySpark - Guide

Original synthetic samples only.

## Core concepts
DataFrames (typed, Catalyst-optimized) over RDDs, lazy transformations vs actions, partitions/shuffles, Catalyst/Tungsten, AQE (adaptive query execution), Structured Streaming with watermarks/checkpoints.

## Best practices
- Schema: explicit StructType on read, no inferSchema in production, handle schema evolution deliberately.
- Pushdown: filter/project early, read Delta/Parquet, partition pruning, predicate pushdown to source.
- Joins: broadcast small tables (broadcast hint), skew handling (AQE skew join, salting), avoid cartesian/cross joins, check join key types/nulls.
- Shuffle: minimize groupBy/join/distinct, repartition/coalesce intentionally, tune shuffle partitions with AQE, avoid collect()/toPandas() on big data.
- UDFs: prefer built-in functions; pandas UDFs/vectorized over row UDFs; register SQL functions sparingly.
- Caching: cache/persist only reused DataFrames, unpersist after, choose storage level deliberately.
- Streaming: checkpoint location per query, watermark for late data, idempotent sink (Delta MERGE/foreachBatch), exactly-once assumptions documented.
- Testing: small synthetic DataFrames, assert schema/rows, test transforms as pure functions, CI with local Spark.
- Observability: log row counts/control totals, Spark UI stage/skew/spill review, explain plans for hot queries.

## Synthetic example
```python
from pyspark.sql import functions as F
silver = (bronze.filter(F.col('order_id').isNotNull())
  .withColumn('status', F.upper(F.trim('status')))
  .dropDuplicates(['order_id']))
gold = silver.groupBy('order_date','status').agg(F.count('*').alias('orders'), F.sum('amount').alias('revenue'))
```

## Anti-patterns
collect() to driver, Python loops over rows, inferSchema, tiny partitions, UDF for built-in logic, no checkpoint in streaming.

## Architecture data flow

```mermaid
flowchart LR
  S[Sources: files, Kafka, JDBC] --> R[Spark read: explicit schema]
  R --> B[(Bronze Delta/Parquet)]
  B --> T[PySpark transforms: filter, join, dedupe]
  T --> SV[(Silver)]
  SV --> A[Aggregations / window functions]
  A --> G[(Gold)]
  G --> BI[BI / SQL endpoint]
  G --> ML[ML features]
```

**Components:** Spark reads with explicit schema and predicate pushdown into Bronze. DataFrame transforms (broadcast joins, AQE, skew handling) produce Silver; aggregations build Gold for BI/ML. Structured Streaming uses checkpoints/watermarks for exactly-once-style sinks.

## Artifacts

| Artifact | Description | Location | Owner | Lifecycle |
|---|---|---|---|---|
| PySpark jobs/notebooks | Batch/stream transforms | Git / workspace | Data Engineering | CI tests, scheduled jobs |
| Delta tables | Bronze/Silver/Gold | Lakehouse/catalog | Data Platform | OPTIMIZE/VACUUM |
| Streaming checkpoints | Offsets/state | Cloud storage | Data Engineering | Per-query, retained |
| UDFs/libraries | Shared functions | Wheel/package repo | Data Platform | Versioned releases |
| Dashboards | Gold consumption | BI workspace | BI team | Certified |
