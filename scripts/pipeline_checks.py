"""Synthetic pipeline quality checks (stdlib). In PySpark, replace rows with DataFrame aggregations."""
from collections import Counter
rows = [
    {"order_id": 1, "status": "PAID", "amount": 100.0},
    {"order_id": 2, "status": "OPEN", "amount": 25.0},
    {"order_id": 2, "status": "OPEN", "amount": 25.0},
]
ALLOWED = {"PAID", "OPEN", "CANCELLED", "REFUNDED"}
ids = [r["order_id"] for r in rows]
checks = {
    "row_count": len(rows),
    "distinct_keys": len(set(ids)),
    "duplicate_keys": [k for k, n in Counter(ids).items() if n > 1],
    "null_keys": sum(1 for i in ids if i is None),
    "bad_status": [r for r in rows if r["status"] not in ALLOWED],
    "negative_amount": [r for r in rows if r["amount"] < 0],
    "amount_total": round(sum(r["amount"] for r in rows), 2),
}
for name, value in checks.items():
    print(name, value)
assert checks["null_keys"] == 0
print("gate: FAIL on duplicates" if checks["duplicate_keys"] else "gate: PASS")
