/*
SHOPSPHERE – BLOCK 1: VERPFLICHTENDE SQL-ABFRAGEN
SQL-Dialekt: SQLite

Enthaltene Aufgaben:
1. Umsatz, Bestellungen und AOV nach Region und Jahr.
2. Top-10-Kunden nach Gesamtausgaben.
3. Umsatz, durchschnittliche Marge und Retourenquote nach Kategorie.
4. Kunden über dem durchschnittlichen Gesamtumsatz.
5. Marketingbudget, attribuierter Umsatz und ROI/ROAS nach Kanal.

Die SQL-Logik wurde gegenüber der geprüften Version nicht verändert.
COUNT(DISTINCT order_id) wird nach Joins verwendet, um Doppelzählungen zu vermeiden.
*/

SELECT
    c.region,
    o.order_year,

    ROUND(SUM(o.net_amount), 2) AS total_net_revenue,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(
        SUM(o.net_amount) / COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value

FROM shopsphere_orders AS o

JOIN shopsphere_customers AS c
    ON o.customer_id = c.customer_id

GROUP BY
    c.region,
    o.order_year

ORDER BY
    c.region,
    o.order_year;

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
    total_spend DESC,
    o.customer_id

LIMIT 10;

SELECT
    p.category,

    ROUND(SUM(oi.line_total), 2) AS total_revenue,

    ROUND(AVG(p.margin_pct), 2) AS average_margin_pct,

    ROUND(
        100.0 * COUNT(
            DISTINCT CASE
                WHEN o.is_returned = 1 THEN o.order_id
            END
        ) / COUNT(DISTINCT o.order_id),
        2
    ) AS return_rate_pct

FROM shopsphere_order_items AS oi

JOIN shopsphere_products AS p
    ON oi.product_id = p.product_id

JOIN shopsphere_orders AS o
    ON oi.order_id = o.order_id

GROUP BY
    p.category

ORDER BY
    total_revenue DESC;

WITH customer_totals AS (

    SELECT
        customer_id,
        SUM(net_amount) AS total_spend
    FROM shopsphere_orders
    GROUP BY customer_id
),

average_spend AS (

    SELECT AVG(total_spend) AS average_customer_spend
    FROM customer_totals
)

SELECT

    COUNT(*) AS above_average_customers,

    ROUND((SELECT average_customer_spend FROM average_spend), 2)
        AS average_customer_spend,

    ROUND(SUM(customer_totals.total_spend), 2)
        AS above_average_revenue,

    ROUND(
        100.0 * SUM(customer_totals.total_spend)
        / (SELECT SUM(net_amount) FROM shopsphere_orders),
        2
    ) AS revenue_share_pct

FROM customer_totals, average_spend

WHERE customer_totals.total_spend > average_spend.average_customer_spend;

SELECT
    channel,

    ROUND(SUM(budget), 2) AS total_budget,

    ROUND(SUM(attributed_revenue), 2)
        AS total_attributed_revenue,

    ROUND(
        1.0 * SUM(attributed_revenue) / SUM(budget),
        2
    ) AS marketing_roi

FROM shopsphere_marketing

GROUP BY
    channel

ORDER BY
    marketing_roi DESC;
