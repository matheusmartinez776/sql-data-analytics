import os
import mysql.connector
db=mysql.connector.connect(host=os.getenv("MYSQL_HOST","127.0.0.1"),user=os.getenv("MYSQL_USER","root"),password=os.environ["MYSQL_PASSWORD"],database="olist")
cur=db.cursor()
for table, expected in {"orders":99441,"customers":99441,"order_items":112650,"order_payments":103886,"products":32951,"sellers":3095,"category_translation":71}.items():
    cur.execute(f"SELECT COUNT(*) FROM {table}")
    actual=cur.fetchone()[0]
    assert actual==expected,(table,actual,expected)
for query in ["SELECT COUNT(*) FROM orders o LEFT JOIN customers c USING(customer_id) WHERE c.customer_id IS NULL","SELECT COUNT(*) FROM order_items i LEFT JOIN orders o USING(order_id) WHERE o.order_id IS NULL","SELECT COUNT(*) FROM order_items WHERE price<0 OR freight_value<0"]:
    cur.execute(query)
    assert cur.fetchone()[0]==0,query
print("Dataset counts and integrity checks passed")
cur.close()
db.close()
