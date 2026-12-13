WITH frequency AS (SELECT c.customer_unique_id,COUNT(*) AS orders FROM orders o JOIN customers c USING(customer_id) WHERE o.order_status='delivered' GROUP BY c.customer_unique_id)
SELECT COUNT(*) AS customers,SUM(orders>1) AS repeat_customers,ROUND(100*AVG(orders>1),2) AS repeat_pct FROM frequency;
WITH reference_date AS (SELECT DATE_ADD(MAX(DATE(order_purchase_timestamp)),INTERVAL 1 DAY) AS ref FROM orders WHERE order_status='delivered'),
order_totals AS (SELECT order_id,SUM(price) AS gmv FROM order_items GROUP BY order_id),
rfm AS (SELECT c.customer_unique_id,DATEDIFF(MAX(r.ref),MAX(o.order_purchase_timestamp)) AS recency,COUNT(*) AS frequency,SUM(COALESCE(t.gmv,0)) AS monetary FROM orders o JOIN customers c USING(customer_id) LEFT JOIN order_totals t USING(order_id) CROSS JOIN reference_date r WHERE o.order_status='delivered' GROUP BY c.customer_unique_id),
scores AS (SELECT *,NTILE(5) OVER(ORDER BY recency DESC,customer_unique_id) AS r,NTILE(5) OVER(ORDER BY frequency,customer_unique_id) AS f,NTILE(5) OVER(ORDER BY monetary,customer_unique_id) AS m FROM rfm)
SELECT r,f,m,COUNT(*) AS customers,ROUND(AVG(monetary),2) AS avg_gmv FROM scores GROUP BY r,f,m ORDER BY r DESC,f DESC,m DESC;
