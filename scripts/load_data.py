import csv
import os
import sys
from pathlib import Path
import mysql.connector

SPECS = {"customers":["customer_id","customer_unique_id","customer_state"],"orders":["order_id","customer_id","order_status","order_purchase_timestamp","order_delivered_customer_date","order_estimated_delivery_date"],"products":["product_id","product_category_name"],"sellers":["seller_id","seller_state"],"order_items":["order_id","order_item_id","product_id","seller_id","price","freight_value"],"order_payments":["order_id","payment_sequential","payment_value","payment_type"],"order_reviews":["review_id","order_id","review_score"],"category_translation":["product_category_name","product_category_name_english"]}

def main(folder):
    db = mysql.connector.connect(host=os.getenv("MYSQL_HOST","127.0.0.1"), user=os.getenv("MYSQL_USER","root"), password=os.environ["MYSQL_PASSWORD"], database="olist")
    cur = db.cursor()
    try:
        for table, cols in SPECS.items():
            filename = "product_category_name_translation.csv" if table == "category_translation" else f"olist_{table}_dataset.csv"
            cur.execute(f"DELETE FROM {table}")
            with (Path(folder)/filename).open(encoding="utf-8-sig", newline="") as f:
                reader = csv.DictReader(f)
                query = f"INSERT INTO {table} ({','.join(cols)}) VALUES ({','.join(['%s']*len(cols))})"
                batch = []
                count = 0
                for row in reader:
                    batch.append(tuple(row[c] or None for c in cols))
                    if len(batch) == 2000:
                        cur.executemany(query,batch)
                        count += len(batch)
                        batch.clear()
                if batch:
                    cur.executemany(query,batch)
                    count += len(batch)
                print(table,count)
        db.commit()
    except Exception:
        db.rollback()
        raise
    finally:
        cur.close()
        db.close()

if __name__ == "__main__":
    main(sys.argv[1])
