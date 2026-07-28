/*
SHOPSPHERE – ERGÄNZENDE SQL-ABFRAGEN
SQL-Dialekt: SQLite

Zweck:
- Datenqualitätsprüfungen;
- Tableau-fertige analytische Datensätze;
- ergänzende Berechnungen für die Business Cases;
- Eingaben und Validierung für den A/B-Test.

Jeden Abschnitt separat ausführen. Aggregierte CSV-Dateien nicht miteinander joinen,
da sie unterschiedliche Granularitäten besitzen. Die fachliche SQL-Logik bleibt unverändert.
*/

SELECT 'shopsphere_orders.order_id' AS check_name, COUNT(*) - COUNT(DISTINCT order_id) AS failures
FROM shopsphere_orders
UNION ALL
SELECT 'shopsphere_order_items.item_id', COUNT(*) - COUNT(DISTINCT item_id)
FROM shopsphere_order_items
UNION ALL
SELECT 'shopsphere_customers.customer_id', COUNT(*) - COUNT(DISTINCT customer_id)
FROM shopsphere_customers
UNION ALL
SELECT 'shopsphere_products.product_id', COUNT(*) - COUNT(DISTINCT product_id)
FROM shopsphere_products;

SELECT 'shopsphere_orders.customer_id -> shopsphere_customers' AS check_name, COUNT(*) AS failures
FROM shopsphere_orders AS o
LEFT JOIN shopsphere_customers AS c
    ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL
UNION ALL
SELECT 'shopsphere_order_items.order_id -> shopsphere_orders', COUNT(*)
FROM shopsphere_order_items AS oi
LEFT JOIN shopsphere_orders AS o
    ON o.order_id = oi.order_id
WHERE o.order_id IS NULL
UNION ALL
SELECT 'shopsphere_order_items.product_id -> shopsphere_products', COUNT(*)
FROM shopsphere_order_items AS oi
LEFT JOIN shopsphere_products AS p
    ON p.product_id = oi.product_id
WHERE p.product_id IS NULL;

SELECT
    COUNT(*) AS rows_outside_tolerance,
    ROUND(MAX(ABS(gross_amount - discount_amount - net_amount)), 4)
        AS max_absolute_difference
FROM shopsphere_orders
WHERE ABS(gross_amount - discount_amount - net_amount) > 0.02;

SELECT
    COUNT(*) AS rows_outside_tolerance,
    ROUND(MAX(ABS(quantity * unit_price - line_total)), 4)
        AS max_absolute_difference
FROM shopsphere_order_items
WHERE ABS(quantity * unit_price - line_total) > 0.02;

WITH item_totals AS (
    SELECT
        order_id,
        SUM(line_total) AS items_line_total
    FROM shopsphere_order_items
    GROUP BY order_id
)
SELECT
    COUNT(*) AS orders_with_mismatch,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM shopsphere_orders), 2)
        AS share_of_orders_pct,
    ROUND(MAX(ABS(it.items_line_total - o.gross_amount)), 2)
        AS largest_absolute_mismatch
FROM shopsphere_orders AS o
JOIN item_totals AS it
    ON it.order_id = o.order_id
WHERE ABS(it.items_line_total - o.gross_amount) > 0.02;

SELECT

    strftime('%Y-%m', order_date) AS year_month,

    ROUND(SUM(net_amount), 2) AS total_net_revenue,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(
        SUM(net_amount) / COUNT(DISTINCT order_id),
        2
    ) AS average_order_value

FROM shopsphere_orders

GROUP BY
    strftime('%Y-%m', order_date)

ORDER BY
    year_month;

SELECT
    COUNT(*) AS total_months,
    ROUND(SUM(monthly_revenue), 2) AS total_net_revenue,
    SUM(monthly_orders) AS total_orders,
    MIN(year_month) AS first_month,
    MAX(year_month) AS last_month

FROM (
    SELECT
        strftime('%Y-%m', order_date) AS year_month,
        SUM(net_amount) AS monthly_revenue,
        COUNT(DISTINCT order_id) AS monthly_orders
    FROM shopsphere_orders
    GROUP BY strftime('%Y-%m', order_date)
) AS monthly_summary;

WITH regional_yearly AS (

    SELECT
        c.region,
        o.order_year,
        SUM(o.net_amount) AS total_net_revenue

    FROM shopsphere_orders AS o

    JOIN shopsphere_customers AS c
        ON o.customer_id = c.customer_id

    GROUP BY
        c.region,
        o.order_year
),

regional_with_previous AS (

    SELECT
        region,
        order_year,
        total_net_revenue,

        LAG(total_net_revenue) OVER (
            PARTITION BY region
            ORDER BY order_year
        ) AS previous_year_revenue

    FROM regional_yearly
)

SELECT
    region,
    order_year,
    ROUND(total_net_revenue, 2) AS total_net_revenue,
    ROUND(previous_year_revenue, 2) AS previous_year_revenue,

    ROUND(
        100.0 * (total_net_revenue - previous_year_revenue)
        / previous_year_revenue,
        2
    ) AS yoy_growth_pct

FROM regional_with_previous

ORDER BY
    region,
    order_year;

SELECT
    o.customer_id,
    c.region,
    c.acquisition_channel,

    ROUND(SUM(o.net_amount), 2) AS total_spend,

    COUNT(DISTINCT o.order_id) AS total_orders

FROM shopsphere_orders AS o

JOIN shopsphere_customers AS c
    ON o.customer_id = c.customer_id

GROUP BY
    o.customer_id,
    c.region,
    c.acquisition_channel

ORDER BY
    total_spend DESC;

WITH customer_discount_stats AS (

    SELECT
        customer_id,
        AVG(discount_pct) AS average_discount_pct,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(net_amount) AS total_spend

    FROM shopsphere_orders

    GROUP BY
        customer_id
)

SELECT

    CASE
        WHEN average_discount_pct > 20
            THEN 'High Discount (>20%)'
        ELSE 'Standard Discount (<=20%)'
    END AS discount_segment,

    COUNT(*) AS total_customers,

    ROUND(AVG(average_discount_pct), 2)
        AS average_discount_pct,

    ROUND(AVG(total_orders), 2)
        AS average_orders_per_customer,

    ROUND(AVG(total_spend), 2)
        AS average_customer_spend,

    ROUND(SUM(total_spend), 2)
        AS total_revenue,

    ROUND(
        SUM(total_spend) / SUM(total_orders),
        2
    ) AS average_order_value

FROM customer_discount_stats

GROUP BY
    discount_segment

ORDER BY
    average_discount_pct;

SELECT
    ab_variant,

    COUNT(DISTINCT order_id) AS total_orders,

    COUNT(DISTINCT customer_id) AS total_customers,

    ROUND(SUM(net_amount), 2) AS total_net_revenue,

    ROUND(AVG(net_amount), 2) AS average_order_value

FROM shopsphere_orders

WHERE order_date >= '2024-06-01'
  AND ab_variant IN ('A', 'B')

GROUP BY
    ab_variant

ORDER BY
    ab_variant;

SELECT
    o.ab_variant,

    CASE
        WHEN julianday(o.order_date) - julianday(c.signup_date)
             BETWEEN 0 AND 60
            THEN 'New'
        ELSE 'Repeat'
    END AS customer_type,

    COUNT(DISTINCT o.order_id) AS total_orders,

    COUNT(DISTINCT o.customer_id) AS total_customers,

    ROUND(SUM(o.net_amount), 2) AS total_net_revenue,

    ROUND(AVG(o.net_amount), 2) AS average_order_value

FROM shopsphere_orders AS o

JOIN shopsphere_customers AS c
    ON o.customer_id = c.customer_id

WHERE o.order_date >= '2024-06-01'
  AND o.ab_variant IN ('A', 'B')

GROUP BY
    o.ab_variant,
    customer_type

ORDER BY
    customer_type,
    o.ab_variant;

WITH customer_metrics AS (
    SELECT
        c.customer_id,

        c.acquisition_channel,

        SUM(o.net_amount) AS customer_spend,

        COUNT(DISTINCT o.order_id) AS customer_orders

    FROM shopsphere_customers AS c

    JOIN shopsphere_orders AS o
        ON c.customer_id = o.customer_id

    GROUP BY
        c.customer_id,
        c.acquisition_channel
)

SELECT
    acquisition_channel,

    COUNT(*) AS total_customers,

    ROUND(AVG(customer_spend), 2) AS average_customer_spend,

    ROUND(SUM(customer_spend), 2) AS total_customer_revenue,

    ROUND(AVG(customer_orders), 2) AS average_orders_per_customer

FROM customer_metrics

GROUP BY acquisition_channel

ORDER BY average_customer_spend DESC;

WITH order_item_totals AS (
    SELECT
        order_id,
        SUM(line_total) AS order_items_line_total
    FROM shopsphere_order_items
    GROUP BY order_id
)
SELECT
    oi.item_id,
    o.order_id,
    o.customer_id,
    o.order_date,
    o.order_year,
    o.order_month,
    c.region,
    o.device,
    o.channel AS sales_channel,
    c.acquisition_channel,
    p.category,
    oi.line_total,
    p.margin_pct,
    o.is_returned,
    o.net_amount,

    o.net_amount
        * oi.line_total
        / NULLIF(oit.order_items_line_total, 0)
        AS allocated_net_revenue

FROM shopsphere_order_items AS oi
JOIN shopsphere_orders AS o
    ON oi.order_id = o.order_id
JOIN shopsphere_customers AS c
    ON o.customer_id = c.customer_id
JOIN shopsphere_products AS p
    ON oi.product_id = p.product_id
JOIN order_item_totals AS oit
    ON oi.order_id = oit.order_id

ORDER BY
    o.order_date,
    oi.item_id;

WITH current_budget AS (
    SELECT
        channel,
        SUM(budget) AS current_budget
    FROM shopsphere_marketing
    GROUP BY channel
),
cuts AS (
    SELECT
        SUM(
            CASE
                WHEN channel = 'Paid Search' THEN current_budget * 0.15
                WHEN channel = 'Social Ads' THEN current_budget * 0.10
                ELSE 0
            END
        ) AS amount_to_reallocate
    FROM current_budget
),
scenario AS (
    SELECT
        cb.channel,
        cb.current_budget,
        CASE
            WHEN cb.channel = 'Paid Search'
                THEN cb.current_budget * 0.85
            WHEN cb.channel = 'Social Ads'
                THEN cb.current_budget * 0.90
            WHEN cb.channel = 'Influencer'
                THEN cb.current_budget + cuts.amount_to_reallocate * 0.40
            WHEN cb.channel = 'Referral'
                THEN cb.current_budget + cuts.amount_to_reallocate * 0.30
            WHEN cb.channel = 'Email'
                THEN cb.current_budget + cuts.amount_to_reallocate * 0.20
            WHEN cb.channel = 'Organic'
                THEN cb.current_budget + cuts.amount_to_reallocate * 0.10
        END AS proposed_budget
    FROM current_budget AS cb
    CROSS JOIN cuts
)
SELECT
    channel,
    ROUND(current_budget, 2) AS current_budget,
    ROUND(
        current_budget * 100.0 / SUM(current_budget) OVER (),
        2
    ) AS current_budget_share_pct,
    ROUND(proposed_budget, 2) AS proposed_budget,
    ROUND(
        proposed_budget * 100.0 / SUM(proposed_budget) OVER (),
        2
    ) AS proposed_budget_share_pct,
    ROUND(proposed_budget - current_budget, 2) AS budget_change
FROM scenario
ORDER BY proposed_budget DESC;

WITH customer_revenue AS (
    SELECT
        customer_id,
        SUM(net_amount) AS customer_revenue
    FROM shopsphere_orders
    GROUP BY customer_id
),
ranked AS (
    SELECT
        customer_id,
        customer_revenue,
        ROW_NUMBER() OVER (
            ORDER BY customer_revenue DESC, customer_id
        ) AS customer_rank,
        COUNT(*) OVER () AS total_customers,
        SUM(customer_revenue) OVER () AS total_revenue
    FROM customer_revenue
),
pareto AS (
    SELECT
        *,
        SUM(customer_revenue) OVER (
            ORDER BY customer_revenue DESC, customer_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_revenue
    FROM ranked
),
top_5 AS (
    SELECT *
    FROM pareto
    WHERE customer_rank <= (total_customers + 19) / 20
),
top_5_median_positions AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            ORDER BY customer_revenue, customer_id
        ) AS ascending_rank,
        COUNT(*) OVER () AS top_5_count
    FROM top_5
),
top_5_summary AS (
    SELECT
        COUNT(*) AS top_5_customers,
        SUM(customer_revenue) AS top_5_revenue,
        MAX(total_revenue) AS total_revenue,
        AVG(customer_revenue) AS top_5_mean_customer_revenue,
        AVG(
            CASE
                WHEN ascending_rank IN (
                    (top_5_count + 1) / 2,
                    (top_5_count + 2) / 2
                )
                THEN customer_revenue
            END
        ) AS top_5_median_customer_revenue,
        MAX(customer_revenue) AS top_5_max_customer_revenue
    FROM top_5_median_positions
)
SELECT
    top_5_customers,
    ROUND(top_5_revenue, 2) AS top_5_revenue,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(
        top_5_revenue * 100.0 / total_revenue,
        2
    ) AS top_5_revenue_share_pct,
    ROUND(top_5_mean_customer_revenue, 2)
        AS top_5_mean_customer_revenue,
    ROUND(top_5_median_customer_revenue, 2)
        AS top_5_median_customer_revenue,
    ROUND(top_5_max_customer_revenue, 2)
        AS top_5_max_customer_revenue,
    ROUND(
        top_5_max_customer_revenue
        / NULLIF(top_5_median_customer_revenue, 0),
        2
    ) AS top_5_max_to_median_ratio,
    ROUND(
        (
            SELECT SUM(customer_revenue) * 100.0 / MAX(total_revenue)
            FROM pareto
            WHERE customer_rank <= (total_customers + 4) / 5
        ),
        2
    ) AS top_20_revenue_share_pct,
    (
        SELECT MIN(customer_rank)
        FROM pareto
        WHERE cumulative_revenue >= total_revenue * 0.80
    ) AS customers_needed_for_80_pct_revenue,
    ROUND(
        (
            SELECT MIN(customer_rank) * 100.0 / MAX(total_customers)
            FROM pareto
            WHERE cumulative_revenue >= total_revenue * 0.80
        ),
        2
    ) AS customer_share_needed_for_80_pct_revenue
FROM top_5_summary;

WITH customer_revenue AS (
    SELECT
        c.customer_id,
        c.region,
        c.acquisition_channel,
        SUM(o.net_amount) AS customer_revenue
    FROM shopsphere_customers AS c
    JOIN shopsphere_orders AS o
        ON c.customer_id = o.customer_id
    GROUP BY
        c.customer_id,
        c.region,
        c.acquisition_channel
),
ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            ORDER BY customer_revenue DESC, customer_id
        ) AS customer_rank,
        COUNT(*) OVER () AS total_customers
    FROM customer_revenue
),
top_5 AS (
    SELECT *
    FROM ranked
    WHERE customer_rank <= (total_customers + 19) / 20
)
SELECT
    region,
    acquisition_channel,
    COUNT(*) AS top_customers,
    ROUND(SUM(customer_revenue), 2) AS top_customer_revenue,
    ROUND(
        SUM(customer_revenue) * 100.0
        / SUM(SUM(customer_revenue)) OVER (),
        2
    ) AS share_of_top_5_revenue_pct
FROM top_5
GROUP BY
    region,
    acquisition_channel
ORDER BY
    region,
    acquisition_channel;

SELECT
    COUNT(*) AS experiment_orders,
    COUNT(ab_variant) AS orders_with_variant,
    COUNT(DISTINCT order_id) AS unique_orders
FROM shopsphere_orders
WHERE order_date >= '2024-06-01';

SELECT
    COUNT(*) AS rows_after_join,
    COUNT(DISTINCT o.order_id) AS unique_orders_after_join
FROM shopsphere_orders AS o
INNER JOIN shopsphere_customers AS c
    ON o.customer_id = c.customer_id
WHERE o.order_date >= '2024-06-01';

WITH variant_summary AS (
    SELECT
        ab_variant,
        COUNT(*) AS total_orders,
        COUNT(DISTINCT customer_id) AS total_customers,
        AVG(net_amount) AS average_order_value
    FROM shopsphere_orders
    WHERE order_date >= '2024-06-01'
      AND ab_variant IN ('A', 'B')
    GROUP BY ab_variant
),
pivoted AS (
    SELECT
        MAX(CASE WHEN ab_variant = 'A' THEN total_orders END) AS orders_a,
        MAX(CASE WHEN ab_variant = 'B' THEN total_orders END) AS orders_b,
        MAX(CASE WHEN ab_variant = 'A' THEN total_customers END) AS customers_a,
        MAX(CASE WHEN ab_variant = 'B' THEN total_customers END) AS customers_b,
        MAX(CASE WHEN ab_variant = 'A' THEN average_order_value END) AS mean_a,
        MAX(CASE WHEN ab_variant = 'B' THEN average_order_value END) AS mean_b
    FROM variant_summary
)
SELECT
    orders_a,
    orders_b,
    customers_a,
    customers_b,
    ROUND(mean_a, 2) AS mean_a,
    ROUND(mean_b, 2) AS mean_b,
    ROUND(mean_b - mean_a, 2) AS difference_b_minus_a,
    ROUND((mean_b - mean_a) * 100.0 / mean_a, 2) AS lift_pct
FROM pivoted;

WITH experiment_orders AS (
    SELECT
        o.order_id,
        o.customer_id,
        o.order_date,
        o.ab_variant,
        o.net_amount,
        c.signup_date,
        CAST(julianday(o.order_date) - julianday(c.signup_date) AS INTEGER)
            AS days_since_signup,
        CASE
            WHEN julianday(o.order_date) - julianday(c.signup_date)
                 BETWEEN 0 AND 60
            THEN 'New'
            ELSE 'Repeat'
        END AS customer_type
    FROM shopsphere_orders AS o
    INNER JOIN shopsphere_customers AS c
        ON o.customer_id = c.customer_id
    WHERE o.order_date >= '2024-06-01'
      AND o.ab_variant IN ('A', 'B')
)
SELECT
    customer_type,
    ab_variant,
    COUNT(*) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    ROUND(AVG(net_amount), 2) AS average_order_value
FROM experiment_orders
GROUP BY customer_type, ab_variant
ORDER BY
    CASE customer_type WHEN 'New' THEN 1 ELSE 2 END,
    ab_variant;

WITH experiment_orders AS (
    SELECT
        o.order_id,
        o.customer_id,
        o.ab_variant,
        o.net_amount,
        CASE
            WHEN julianday(o.order_date) - julianday(c.signup_date)
                 BETWEEN 0 AND 60
            THEN 'New'
            ELSE 'Repeat'
        END AS customer_type
    FROM shopsphere_orders AS o
    INNER JOIN shopsphere_customers AS c
        ON o.customer_id = c.customer_id
    WHERE o.order_date >= '2024-06-01'
      AND o.ab_variant IN ('A', 'B')
),
segment_summary AS (
    SELECT
        customer_type,
        ab_variant,
        COUNT(*) AS total_orders,
        AVG(net_amount) AS average_order_value
    FROM experiment_orders
    GROUP BY customer_type, ab_variant
),
pivoted AS (
    SELECT
        customer_type,
        MAX(CASE WHEN ab_variant = 'A' THEN total_orders END) AS orders_a,
        MAX(CASE WHEN ab_variant = 'B' THEN total_orders END) AS orders_b,
        MAX(CASE WHEN ab_variant = 'A' THEN average_order_value END) AS mean_a,
        MAX(CASE WHEN ab_variant = 'B' THEN average_order_value END) AS mean_b
    FROM segment_summary
    GROUP BY customer_type
)
SELECT
    customer_type,
    orders_a,
    orders_b,
    ROUND(mean_a, 2) AS mean_a,
    ROUND(mean_b, 2) AS mean_b,
    ROUND(mean_b - mean_a, 2) AS difference_b_minus_a,
    ROUND((mean_b - mean_a) * 100.0 / mean_a, 2) AS lift_pct
FROM pivoted
ORDER BY CASE customer_type WHEN 'New' THEN 1 ELSE 2 END;

WITH experiment_orders AS (
    SELECT
        o.order_id,
        CASE
            WHEN julianday(o.order_date) - julianday(c.signup_date)
                 BETWEEN 0 AND 60
            THEN 'New'
            ELSE 'Repeat'
        END AS customer_type
    FROM shopsphere_orders AS o
    INNER JOIN shopsphere_customers AS c
        ON o.customer_id = c.customer_id
    WHERE o.order_date >= '2024-06-01'
      AND o.ab_variant IN ('A', 'B')
)
SELECT
    customer_type,
    COUNT(*) AS total_orders
FROM experiment_orders
GROUP BY customer_type
UNION ALL
SELECT
    'All' AS customer_type,
    COUNT(*) AS total_orders
FROM experiment_orders;

SELECT
    o.order_id,
    o.customer_id,
    o.order_date,
    o.order_year,
    o.order_month,
    o.device,
    o.channel AS sales_channel,
    c.region,
    c.country,
    c.acquisition_channel,
    o.ab_variant,
    o.net_amount,
    CAST(julianday(o.order_date) - julianday(c.signup_date) AS INTEGER)
        AS days_since_signup,
    CASE
        WHEN julianday(o.order_date) - julianday(c.signup_date)
             BETWEEN 0 AND 60
        THEN 'New'
        ELSE 'Repeat'
    END AS customer_type
FROM shopsphere_orders AS o
INNER JOIN shopsphere_customers AS c
    ON o.customer_id = c.customer_id
WHERE o.order_date >= '2024-06-01'
  AND o.ab_variant IN ('A', 'B')
ORDER BY o.order_date, o.order_id;
