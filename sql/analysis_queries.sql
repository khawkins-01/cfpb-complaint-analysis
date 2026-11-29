-- ============================================================
-- CFPB Complaint Analysis: Bank of America, Wells Fargo, Truist
-- Database: SQLite (data/processed/complaints.db), table: complaints
-- Data: CFPB complaints received 2025-11-27 to 2026-11-25
-- Notes: got_relief is 1/0 for closed complaints and empty for "In progress".
--        full_month = 1 excludes the partial first and last months.
-- ============================================================


-- Q1: Complaints per month by bank (full months only)
SELECT year_month,
       bank,
       COUNT(*) AS complaints
FROM complaints
WHERE full_month = 1
GROUP BY year_month, bank
ORDER BY year_month, bank;


-- Q2: Relief rate by bank (closed complaints only)
SELECT bank,
       COUNT(*) AS closed_complaints,
       CAST(SUM(got_relief) AS INTEGER) AS relief_count,
       ROUND(100.0 * AVG(got_relief), 1) AS relief_rate_pct
FROM complaints
WHERE is_closed = 1
GROUP BY bank
ORDER BY relief_rate_pct DESC;


-- Q3: Relief rate by bank and product (minimum 100 closed complaints)
SELECT bank,
       product_group,
       COUNT(*) AS closed_complaints,
       ROUND(100.0 * AVG(got_relief), 1) AS relief_rate_pct
FROM complaints
WHERE is_closed = 1
GROUP BY bank, product_group
HAVING COUNT(*) >= 100
ORDER BY product_group, relief_rate_pct DESC;


-- Q4: Top 3 issues per product group (CTE + ROW_NUMBER window function)
WITH issue_counts AS (
    SELECT product_group, issue, COUNT(*) AS complaints
    FROM complaints
    GROUP BY product_group, issue
),
ranked AS (
    SELECT product_group, issue, complaints,
           ROW_NUMBER() OVER (
               PARTITION BY product_group
               ORDER BY complaints DESC
           ) AS rank_in_group
    FROM issue_counts
)
SELECT product_group, rank_in_group, issue, complaints
FROM ranked
WHERE rank_in_group <= 3
ORDER BY product_group, rank_in_group;


-- Q5: Month-over-month change in complaints (LAG window function)
WITH monthly AS (
    SELECT year_month, COUNT(*) AS complaints
    FROM complaints
    WHERE full_month = 1
    GROUP BY year_month
)
SELECT year_month,
       complaints,
       LAG(complaints) OVER (ORDER BY year_month) AS prev_month,
       ROUND(100.0 * (complaints - LAG(complaints) OVER (ORDER BY year_month))
             / LAG(complaints) OVER (ORDER BY year_month), 1) AS pct_change
FROM monthly
ORDER BY year_month;


-- Q6: Product mix as a share of each bank's complaints
SELECT bank,
       product_group,
       COUNT(*) AS complaints,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY bank), 1) AS pct_of_bank
FROM complaints
GROUP BY bank, product_group
ORDER BY bank, pct_of_bank DESC;