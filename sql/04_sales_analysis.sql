WITH monthly AS (SELECT DATE_FORMAT(o.order_purchase_timestamp,'%Y-%m') AS month,SUM(i.price) AS gmv,COUNT(DISTINCT o.order_id) AS orders FROM orders o JOIN order_items i USING(order_id) WHERE o.order_status='delivered' GROUP BY month),
previous AS (SELECT monthly.*, LAG(gmv) OVER(ORDER BY month) AS previous_gmv, LAG(month) OVER(ORDER BY month) AS previous_month FROM monthly)
SELECT *, CASE WHEN PERIOD_DIFF(REPLACE(month,'-',''),REPLACE(previous_month,'-',''))=1 THEN ROUND(100*(gmv-previous_gmv)/NULLIF(previous_gmv,0),2) END AS growth_pct FROM previous;
SELECT COALESCE(t.product_category_name_english,p.product_category_name,'unknown') AS category,SUM(i.price) AS gmv FROM order_items i JOIN orders o USING(order_id) JOIN products p USING(product_id) LEFT JOIN category_translation t USING(product_category_name) WHERE o.order_status='delivered' GROUP BY category ORDER BY gmv DESC LIMIT 10;
SELECT c.customer_state,SUM(i.price) AS gmv FROM orders o JOIN customers c USING(customer_id) JOIN order_items i USING(order_id) WHERE o.order_status='delivered' GROUP BY c.customer_state ORDER BY gmv DESC;
WITH seller_sales AS (SELECT i.seller_id,SUM(i.price) AS gmv FROM order_items i JOIN orders o USING(order_id) WHERE o.order_status='delivered' GROUP BY i.seller_id)
SELECT *,DENSE_RANK() OVER(ORDER BY gmv DESC) AS seller_rank FROM seller_sales ORDER BY seller_rank LIMIT 10;
