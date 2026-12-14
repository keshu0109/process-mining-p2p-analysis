-- Query 1: average duration and rework rate by item category
SELECT item_category, COUNT(*) AS cases, ROUND(AVG(days), 1) AS avg_days, ROUND(AVG(has_rework) * 100, 1) AS rework_pct
FROM cases GROUP BY item_category ORDER BY avg_days DESC;

-- Query 2: the 3 slowest cases in each category (CTE and window function)
WITH ranked AS (
    SELECT case_id, item_category, ROUND(days, 1) AS days,
           ROW_NUMBER() OVER (PARTITION BY item_category ORDER BY days DESC) AS rn
    FROM cases
)
SELECT * FROM ranked WHERE rn <= 3 ORDER BY item_category, rn;

-- Query 3: cases with and without rework
SELECT has_rework, COUNT(*) AS cases, ROUND(AVG(days), 1) AS avg_days
FROM cases GROUP BY has_rework;

-- Query 4: top 10 variants and their average duration
SELECT v.variant_id, v.cases, v.share_pct, ROUND(AVG(c.days), 1) AS avg_days
FROM variants v JOIN cases c ON c.variant_id = v.variant_id
WHERE v.variant_id <= 10
GROUP BY v.variant_id, v.cases, v.share_pct ORDER BY v.variant_id;

-- Query 5: transitions with the largest total waiting time
SELECT activity, next_activity, count, ROUND(mean, 1) AS avg_days, ROUND(sum / 1000, 0) AS total_k_days
FROM transitions ORDER BY sum DESC LIMIT 10;
