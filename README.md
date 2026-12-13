# E-Commerce SQL Data Analytics

AI-assisted learning portfolio project using MySQL 8 to analyze Brazilian marketplace orders, sales, customer retention and logistics.

## Source
Olist & Sionek (2018), [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), DOI 10.34740/KAGGLE/DSV/195341, CC BY-NC-SA 4.0. Educational, noncommercial use. Raw data is not committed. Eight analytical tables are loaded; geolocation is excluded because state-level analysis does not need ZIP coordinates.

## Run
Download and extract the original CSV files into data/. Start MySQL 8 and create the schema:
```sh
mysql -u root -p < sql/01_schema.sql
pip install -r requirements.txt
export MYSQL_USER=root
# Set MYSQL_PASSWORD in your environment securely.
python scripts/load_data.py data
mysql -u root -p olist < sql/02_data_quality.sql
mysql -u root -p olist < sql/03_business_kpis.sql
mysql -u root -p olist < sql/04_sales_analysis.sql
mysql -u root -p olist < sql/05_customer_segmentation.sql
mysql -u root -p olist < sql/06_delivery_analysis.sql
python tests/validate.py
```
The loader replaces the eight tables' contents in a single transaction. Use a dedicated demo database. 

## Metric definitions
Delivered orders only for sales and repeat purchase metrics. Merchandise GMV is item price, excluding freight; payments are separate and may include freight. Neither is profit or Olist revenue. Preaggregate one-to-many tables before joining to prevent fan-out. Repeat customers use customer_unique_id. RFM uses the day after the last delivered purchase as reference, with relative quintiles and deterministic tie-breaking. Delivery delay compares calendar dates, not midnight timestamps. Reviews are averaged per order before analysis. Partial months and observational associations require caution.

## Results
Pending real-data execution. CI attempts download from Kaggle and validates counts and joins before running queries. No credentials are committed.
