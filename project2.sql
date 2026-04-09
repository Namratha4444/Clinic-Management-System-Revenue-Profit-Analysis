SELECT 
    sales_channel,
    SUM(amount) AS total_revenue
FROM clinic_sales
WHERE datetime >= '2021-01-01'
  AND datetime < '2022-01-01'
GROUP BY sales_channel;
SELECT 
    cs.uid,
    c.name,
    SUM(cs.amount) AS total_spent
FROM clinic_sales cs
JOIN customer c 
    ON cs.uid = c.uid
WHERE cs.datetime >= '2021-01-01'
  AND cs.datetime < '2022-01-01'
GROUP BY cs.uid, c.name
ORDER BY total_spent DESC
LIMIT 10;
WITH revenue AS (
    SELECT 
      DATE_FORMAT(datetime, '%Y-%m-01') AS month,
        SUM(amount) AS revenue
    FROM clinic_sales
    WHERE datetime >= '2021-01-01'
      AND datetime < '2022-01-01'
    GROUP BY month
),
expense AS (
    SELECT 
        DATE_FORMAT(datetime, '%Y-%m-01') AS month,
        SUM(amount) AS expense
    FROM expenses
    WHERE datetime >= '2021-01-01'
      AND datetime < '2022-01-01'
    GROUP BY month
)
SELECT 
    r.month,
    r.revenue,
    COALESCE(e.expense, 0) AS expense,
    (r.revenue - COALESCE(e.expense, 0)) AS profit,
    CASE 
        WHEN (r.revenue - COALESCE(e.expense, 0)) > 0 THEN 'Profitable'
        ELSE 'Not Profitable'
    END AS status
FROM revenue r
LEFT JOIN expense e 
    ON r.month = e.month
ORDER BY r.month;
WITH clinic_profit AS (
    SELECT 
        cl.city,
        cl.cid,
        cl.clinic_name,
        SUM(cs.amount) - COALESCE(SUM(e.amount), 0) AS profit
    FROM clinics cl
    LEFT JOIN clinic_sales cs 
        ON cl.cid = cs.cid
        AND cs.datetime >= '2021-09-01'
        AND cs.datetime < '2021-10-01'
    LEFT JOIN expenses e 
        ON cl.cid = e.cid
        AND e.datetime >= '2021-09-01'
        AND e.datetime < '2021-10-01'
    GROUP BY cl.city, cl.cid, cl.clinic_name
),
ranked AS (
    SELECT *,
        RANK() OVER (PARTITION BY city ORDER BY profit DESC) AS rnk
    FROM clinic_profit
)
SELECT *
FROM ranked
WHERE rnk = 1;
WITH clinic_profit AS (
    SELECT 
        cl.state,
        cl.cid,
        cl.clinic_name,
        SUM(cs.amount) - COALESCE(SUM(e.amount), 0) AS profit
    FROM clinics cl
    LEFT JOIN clinic_sales cs 
        ON cl.cid = cs.cid
        AND cs.datetime >= '2021-09-01'
        AND cs.datetime < '2021-10-01'
    LEFT JOIN expenses e 
        ON cl.cid = e.cid
        AND e.datetime >= '2021-09-01'
        AND e.datetime < '2021-10-01'
    GROUP BY cl.state, cl.cid, cl.clinic_name
),
ranked AS (
    SELECT *,
        DENSE_RANK() OVER (
            PARTITION BY state 
            ORDER BY profit ASC
        ) AS rnk
    FROM clinic_profit
)
SELECT *
FROM ranked
WHERE rnk = 2;