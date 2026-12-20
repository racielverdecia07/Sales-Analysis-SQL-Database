-- =====================================================================
-- Cafe Sales Database - schema
-- Four related tables for a fictional (simulated) campus cafe.
--   products      one row per product (price and cost)
--   months        one row per month (marketing spend)
--   monthly_sales units sold: one row per product per month
--   fixed_costs   monthly rent, wages, and other expenses
-- PRIMARY KEY = unique ID for each row.  FOREIGN KEY = links to another table.
-- =====================================================================

DROP TABLE IF EXISTS monthly_sales;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS months;
DROP TABLE IF EXISTS fixed_costs;

CREATE TABLE products (
    product_id    INTEGER PRIMARY KEY,
    product_name  TEXT    NOT NULL UNIQUE,
    unit_price    REAL    NOT NULL CHECK (unit_price > 0),
    unit_cost     REAL    NOT NULL CHECK (unit_cost >= 0)
);

CREATE TABLE months (
    month_num        INTEGER PRIMARY KEY CHECK (month_num BETWEEN 1 AND 12),
    month_name       TEXT    NOT NULL,
    marketing_spend  REAL    NOT NULL CHECK (marketing_spend >= 0)
);

CREATE TABLE monthly_sales (
    sale_id     INTEGER PRIMARY KEY,
    month_num   INTEGER NOT NULL,
    product_id  INTEGER NOT NULL,
    units_sold  INTEGER NOT NULL CHECK (units_sold >= 0),
    FOREIGN KEY (month_num)  REFERENCES months(month_num),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    UNIQUE (month_num, product_id)
);

CREATE TABLE fixed_costs (
    cost_name       TEXT PRIMARY KEY,
    monthly_amount  REAL NOT NULL CHECK (monthly_amount >= 0)
);
