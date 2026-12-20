-- =====================================================================
-- Cafe Sales Database - analysis queries
-- Revenue = units_sold x unit_price.  Gross profit = units_sold x (price - cost).
-- Net operating income = gross profit - marketing spend - fixed costs.
-- =====================================================================

-- Query 1: View all products (SELECT basics)
SELECT * FROM products;

-- Query 2: Units sold and revenue by product (JOIN, SUM, GROUP BY, ORDER BY)
SELECT p.product_name,
       SUM(s.units_sold)                         AS units_sold,
       ROUND(SUM(s.units_sold * p.unit_price), 2) AS revenue
FROM monthly_sales s
JOIN products p ON s.product_id = p.product_id
GROUP BY p.product_name
ORDER BY revenue DESC;

-- Query 3: Gross profit and gross margin % by product (calculated columns)
SELECT p.product_name,
       ROUND(SUM(s.units_sold * (p.unit_price - p.unit_cost)), 2) AS gross_profit,
       ROUND(100.0 * SUM(s.units_sold * (p.unit_price - p.unit_cost))
                   / SUM(s.units_sold * p.unit_price), 1)         AS gross_margin_pct
FROM monthly_sales s
JOIN products p ON s.product_id = p.product_id
GROUP BY p.product_name
ORDER BY gross_margin_pct DESC;

-- Query 4: Revenue and gross profit by month (JOIN across 3 tables)
SELECT m.month_name,
       ROUND(SUM(s.units_sold * p.unit_price), 2)                  AS revenue,
       ROUND(SUM(s.units_sold * (p.unit_price - p.unit_cost)), 2)  AS gross_profit
FROM monthly_sales s
JOIN products p ON s.product_id = p.product_id
JOIN months   m ON s.month_num  = m.month_num
GROUP BY m.month_num, m.month_name
ORDER BY m.month_num;

-- Query 5: Monthly income statement (CTE + subquery)
WITH monthly AS (
    SELECT s.month_num,
           SUM(s.units_sold * p.unit_price)                  AS revenue,
           SUM(s.units_sold * (p.unit_price - p.unit_cost))  AS gross_profit
    FROM monthly_sales s
    JOIN products p ON s.product_id = p.product_id
    GROUP BY s.month_num
)
SELECT m.month_name,
       ROUND(mo.revenue, 2)      AS revenue,
       ROUND(mo.gross_profit, 2) AS gross_profit,
       m.marketing_spend,
       (SELECT SUM(monthly_amount) FROM fixed_costs) AS fixed_costs,
       ROUND(mo.gross_profit - m.marketing_spend
             - (SELECT SUM(monthly_amount) FROM fixed_costs), 2) AS net_operating_income
FROM monthly mo
JOIN months m ON mo.month_num = m.month_num
ORDER BY m.month_num;

-- Query 6: Months that lost money (two CTEs + WHERE)
WITH monthly AS (
    SELECT s.month_num,
           SUM(s.units_sold * (p.unit_price - p.unit_cost)) AS gross_profit
    FROM monthly_sales s
    JOIN products p ON s.product_id = p.product_id
    GROUP BY s.month_num
),
income AS (
    SELECT m.month_name,
           mo.gross_profit - m.marketing_spend
           - (SELECT SUM(monthly_amount) FROM fixed_costs) AS net_income
    FROM monthly mo
    JOIN months m ON mo.month_num = m.month_num
)
SELECT month_name, ROUND(net_income, 2) AS net_operating_income
FROM income
WHERE net_income < 0
ORDER BY net_income;

-- Query 7: Top 3 months by revenue (ORDER BY + LIMIT)
SELECT m.month_name,
       ROUND(SUM(s.units_sold * p.unit_price), 2) AS revenue
FROM monthly_sales s
JOIN products p ON s.product_id = p.product_id
JOIN months   m ON s.month_num  = m.month_num
GROUP BY m.month_num, m.month_name
ORDER BY revenue DESC
LIMIT 3;

-- Query 8: Each product's share of total revenue (subquery)
SELECT p.product_name,
       ROUND(SUM(s.units_sold * p.unit_price), 2) AS revenue,
       ROUND(100.0 * SUM(s.units_sold * p.unit_price) /
             (SELECT SUM(s2.units_sold * p2.unit_price)
              FROM monthly_sales s2
              JOIN products p2 ON s2.product_id = p2.product_id), 1) AS pct_of_total_revenue
FROM monthly_sales s
JOIN products p ON s.product_id = p.product_id
GROUP BY p.product_name
ORDER BY revenue DESC;

-- Query 9: Months with above-average marketing spend (subquery in WHERE)
SELECT month_name, marketing_spend
FROM months
WHERE marketing_spend > (SELECT AVG(marketing_spend) FROM months)
ORDER BY marketing_spend DESC;

-- Query 10: Running total of revenue through the year (stretch: window function)
WITH monthly AS (
    SELECT m.month_num, m.month_name,
           SUM(s.units_sold * p.unit_price) AS revenue
    FROM monthly_sales s
    JOIN products p ON s.product_id = p.product_id
    JOIN months   m ON s.month_num  = m.month_num
    GROUP BY m.month_num, m.month_name
)
SELECT month_name,
       ROUND(revenue, 2) AS revenue,
       ROUND(SUM(revenue) OVER (ORDER BY month_num), 2) AS running_total
FROM monthly
ORDER BY month_num;
