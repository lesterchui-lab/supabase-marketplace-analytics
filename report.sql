-- Paste this entire statement into the Supabase SQL Editor or run with psql.
-- Synthetic, single-currency orders. One row per order. No persistent objects.
WITH orders(placed_on, buyer, amount_usd, status) AS (
  VALUES
    (DATE '2026-03-01','A',120.00,'paid'),
    (DATE '2026-03-01','B', 80.00,'paid'),
    (DATE '2026-03-01','C',100.00,'paid'),
    (DATE '2026-03-02','A',180.00,'paid'),
    (DATE '2026-03-02','A',120.00,'paid'),
    (DATE '2026-03-02','D',100.00,'paid'),
    (DATE '2026-03-02','E',500.00,'refunded')
), days AS (
  SELECT DATE '2026-03-01' + n AS day FROM generate_series(0, 2) AS g(n)
), paid AS (
  SELECT * FROM orders WHERE status = 'paid'
), buyers AS (
  SELECT DISTINCT placed_on, buyer FROM paid
), daily AS (
  SELECT d.day, coalesce(sum(p.amount_usd), 0) AS gmv_usd,
         count(p.buyer) AS paid_orders, count(DISTINCT p.buyer) AS active_buyers,
         round(avg(p.amount_usd), 2) AS aov_usd,
         round(coalesce(sum(p.amount_usd), 0) * 0.05, 2) AS fee_revenue_usd
  FROM days d LEFT JOIN paid p ON p.placed_on = d.day GROUP BY d.day
), retention AS (
  SELECT prev.placed_on + 1 AS day,
         round(100.0 * count(curr.buyer) / count(*), 2) AS prior_day_retention_pct
  FROM buyers prev LEFT JOIN buyers curr
    ON curr.buyer = prev.buyer AND curr.placed_on = prev.placed_on + 1
  GROUP BY prev.placed_on
)
SELECT * FROM daily LEFT JOIN retention USING (day) ORDER BY day;
