# Cafe Sales SQL Database

A SQL project that stores a year of simulated café sales in a relational database and answers business questions with queries.

**Note:** All data is simulated (randomly generated). No real company data is used.

## What it does
- Designs a 4-table relational database (products, months, monthly_sales, fixed_costs) with primary keys, foreign keys, and constraints
- Uses 10 queries to answer business questions: revenue and profit by product and month, monthly income statement, loss-making months, top months, product share of revenue, and a running total
- Uses JOINs, GROUP BY, aggregate functions, subqueries, CTEs, and a window function

## Files
- `schema.sql`: creates the tables
- `queries.sql`: the 10 analysis queries, each with a plain-English title
- `build_database.py`: builds `cafe.db`, loads the data, runs every query
- `cafe.db`: the finished SQLite database
- `query_results.txt`: the output of all 10 queries

## How to run
1. Install Python 3 (SQLite is built in)
2. Run: `python build_database.py`
3. Open `cafe.db` in DB Browser for SQLite to run your own queries

## Tools
SQL (SQLite), Python (sqlite3)

## Skills shown
Database design, SQL querying, data analysis, financial metrics
