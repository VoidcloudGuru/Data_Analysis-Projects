CREATE DATABASE supply_chain;
use supply_chain;

-- creating a staging table
CREATE TABLE stg_orders (
type_of_transaction TEXT,
real_day_for_shipping TEXT,
scheduled_day_for_shipment TEXT,
benefit_per_order TEXT,
sales_per_customer TEXT,
delivery_status TEXT,
late_delivery_risk TEXT,
category_Id TEXT,
category_name TEXT,
customer_city TEXT,
customer_country TEXT,
customer_email TEXT,
customer_Fname TEXT,
customer_Id TEXT,
customer_Lname TEXT,
customer_password TEXT,
customer_segment TEXT,
customer_state TEXT,
customer_street TEXT,
customer_zipcode TEXT,
department_Id TEXT,
department_name TEXT,
latitude TEXT,
longitude TEXT,
market TEXT,
order_city TEXT,
order_country TEXT,
order_customer_Id TEXT,
order_date TEXT,
order_Id TEXT,
order_Item_Cardprod_Id TEXT,
order_Item_discount TEXT,
order_Item_discount_rate TEXT,
order_Item_Id TEXT,
order_Item_product_price TEXT,
order_Item_profit_ratio TEXT,
order_Item_quantity TEXT,
sales TEXT,
order_Item_total TEXT,
order_profit_per_order TEXT,
order_region TEXT,
order_state TEXT,
order_status TEXT,
product_card_Id TEXT,
product_category_Id TEXT,
product_description TEXT,
product_Image TEXT,
product_name TEXT,
product_price TEXT,
product_status TEXT,
shipping_date TEXT,
shipping_mode TEXT);

SET GLOBAL local_infile = 1;
USE supply_chain;

-- Loading the csv file from my local files
LOAD DATA LOCAL INFILE 'X:/Data_Analysis-Projects/data/DataCoSupplyChainDataset.csv'
INTO TABLE stg_orders
CHARACTER SET latin1
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- row count 
SELECT COUNT(*) FROM stg_orders;
SELECT * FROM stg_orders LIMIT 10;
SELECT COUNT(DISTINCT order_id) FROM stg_orders;

-- had missed a column and added it 
ALTER TABLE stg_orders ADD COLUMN order_zipcode TEXT AFTER order_status;

-- truncated the table then reran the local infile 
TRUNCATE TABLE stg_orders;