"""
Builds cafe.db from schema.sql, loads simulated data, runs every query in
queries.sql, and saves the output to query_results.txt.
All data is SIMULATED (random numbers). Uses the same data as the
Business Performance Analyzer project.
Run:  python build_database.py     (needs only Python 3; sqlite3 is built in)
"""
import math
import random
import re
import sqlite3
from pathlib import Path

HERE = Path(__file__).parent
DB_FILE = HERE / "cafe.db"

random.seed(7)  # same data every run

MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun",
          "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
PRODUCTS = {  # name: (price, cost, typical units per month)
    "Coffee":      (4.50, 1.10, 2400),
    "Pastry":      (3.75, 1.40, 1100),
    "Sandwich":    (8.50, 3.60, 700),
    "Merchandise": (18.00, 9.00, 90),
}
FIXED_COSTS = [("Rent", 3500), ("Wages", 7500), ("Other expenses", 1800)]

# ---- generate simulated data ----
marketing = {m: random.randint(500, 1500) for m in MONTHS}
sales = []  # (month_num, product_id, units)
for idx, month in enumerate(MONTHS):
    season = 1 + 0.15 * math.sin((idx - 2) / 12 * 2 * math.pi)
    boost = 1 + 0.0004 * (marketing[month] - 1000)
    for pid, (name, (price, cost, base)) in enumerate(PRODUCTS.items(), start=1):
        units = round(base * season * boost * random.uniform(0.92, 1.08))
        sales.append((idx + 1, pid, units))

# ---- build the database ----
if DB_FILE.exists():
    DB_FILE.unlink()
conn = sqlite3.connect(DB_FILE)
conn.execute("PRAGMA foreign_keys = ON")
conn.executescript((HERE / "schema.sql").read_text())

conn.executemany(
    "INSERT INTO products (product_id, product_name, unit_price, unit_cost) VALUES (?,?,?,?)",
    [(i, n, v[0], v[1]) for i, (n, v) in enumerate(PRODUCTS.items(), start=1)])
conn.executemany(
    "INSERT INTO months (month_num, month_name, marketing_spend) VALUES (?,?,?)",
    [(i, m, marketing[m]) for i, m in enumerate(MONTHS, start=1)])
conn.executemany(
    "INSERT INTO monthly_sales (month_num, product_id, units_sold) VALUES (?,?,?)", sales)
conn.executemany("INSERT INTO fixed_costs (cost_name, monthly_amount) VALUES (?,?)", FIXED_COSTS)
conn.commit()

# ---- run each query and save the results ----
text = (HERE / "queries.sql").read_text()
parts = re.split(r"(?m)^-- Query (\d+): (.*)$", text)
out = []
for i in range(1, len(parts), 3):
    num, title, sql = parts[i], parts[i + 1], parts[i + 2].strip()
    cur = conn.execute(sql)
    cols = [c[0] for c in cur.description]
    rows = cur.fetchall()
    widths = [max(len(str(c)), *(len(str(r[j])) for r in rows)) for j, c in enumerate(cols)]
    out.append(f"Query {num}: {title}")
    out.append("  ".join(str(c).ljust(w) for c, w in zip(cols, widths)))
    out.append("  ".join("-" * w for w in widths))
    for r in rows:
        out.append("  ".join(str(v).ljust(w) for v, w in zip(r, widths)))
    out.append("")
(HERE / "query_results.txt").write_text("\n".join(out))
conn.close()
print(f"Built {DB_FILE.name} and wrote query_results.txt ({len(parts)//3} queries)")
