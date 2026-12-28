# Validation Rules - Data Engineering

| Layer | Check | Rule |
|---|---|---|
| Bronze | Schema/volume | Expected columns; row count within 50%-200% of trailing median |
| Bronze | Freshness | Ingested within SLA |
| Silver | Keys | Not null, unique at grain |
| Silver | Domains | Status/currency in accepted values |
| Silver | Amounts | DECIMAL, no unexpected negatives |
| Silver | Referential | FK matches dimension or Unknown member |
| Gold | Totals | Reconciles to Silver within 0.01 |
| Gold | Freshness | Published by SLA; no stale partitions |

Fail the gate on key/total/domain failures; warn on volume/freshness anomalies with alert and runbook link. Quarantine rejected rows with reason codes.
