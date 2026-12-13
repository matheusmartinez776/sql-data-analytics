SELECT order_status, COUNT(*) AS orders FROM orders GROUP BY order_status;
SELECT COUNT(*) AS missing_customer FROM orders o LEFT JOIN customers c USING(customer_id) WHERE c.customer_id IS NULL;
SELECT COUNT(*) AS orphan_items FROM order_items i LEFT JOIN orders o USING(order_id) WHERE o.order_id IS NULL;
SELECT COUNT(*) AS missing_category FROM products WHERE product_category_name IS NULL;
