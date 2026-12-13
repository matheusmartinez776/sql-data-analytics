WITH items AS (SELECT order_id,SUM(price) AS gmv,SUM(freight_value) AS freight FROM order_items GROUP BY order_id),
payments AS (SELECT order_id,SUM(payment_value) AS paid FROM order_payments GROUP BY order_id)
SELECT COUNT(*) AS delivered_orders, COUNT(DISTINCT c.customer_unique_id) AS customers, SUM(i.gmv) AS merchandise_gmv_brl, SUM(i.freight) AS freight_brl, SUM(p.paid) AS payments_brl, AVG(i.gmv) AS average_item_gmv_per_order
FROM orders o JOIN customers c USING(customer_id) LEFT JOIN items i USING(order_id) LEFT JOIN payments p USING(order_id) WHERE o.order_status='delivered';
