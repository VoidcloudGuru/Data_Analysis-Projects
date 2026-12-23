SHOW DATABASES;
USE supply_chain;
SHOW TABLES;

-- checking for the structure
DESCRIBE stg_orders;

SELECT * 
FROM stg_orders
LIMIT 10;

-- checking for dataset size 
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT order_Id) AS unique_orders,
    COUNT(DISTINCT order_Item_Id) AS unique_order_items
FROM stg_orders;

-- checking for missing values
SELECT
    COUNT(*) AS total_records,

    SUM(CASE WHEN order_Id IS NULL
        OR TRIM(order_Id) = '' THEN 1 ELSE 0 END) AS missing_order_id,

    SUM(CASE WHEN order_Item_Id IS NULL
        OR TRIM(order_Item_Id) = '' THEN 1 ELSE 0 END) AS missing_order_item_id,

    SUM(CASE WHEN product_name IS NULL
        OR TRIM(product_name) = '' THEN 1 ELSE 0 END) AS missing_product_name,

    SUM(CASE WHEN order_region IS NULL
        OR TRIM(order_region) = '' THEN 1 ELSE 0 END) AS missing_region,

    SUM(CASE WHEN shipping_mode IS NULL
        OR TRIM(shipping_mode) = '' THEN 1 ELSE 0 END) AS missing_shipping_mode,

    SUM(CASE WHEN order_profit_per_order IS NULL
        OR TRIM(order_profit_per_order) = '' THEN 1 ELSE 0 END) AS missing_profit

FROM stg_orders;

-- check for duplicates in order_item_Id 
SELECT
    order_Item_Id,
    COUNT(*) AS occurrences
FROM stg_orders
GROUP BY order_Item_Id
HAVING COUNT(*) > 1;

-- Checking for categorical consistency

-- Shipping modes
SELECT
    shipping_mode,
    COUNT(*) AS total_records
FROM stg_orders
GROUP BY shipping_mode
ORDER BY total_records DESC;

-- Delivery status
SELECT
delivery_status,
    COUNT(*) AS total_records
FROM stg_orders
GROUP BY delivery_status
ORDER BY total_records DESC;

-- customer segments
SELECT
    customer_segment,
    COUNT(*) AS total_records
FROM stg_orders
GROUP BY customer_segment
ORDER BY total_records DESC;

-- checking numerical values
SELECT
    MIN(sales) AS minimum_sales,
    MAX(sales) AS maximum_sales,
    AVG(sales) AS average_sales,

    MIN(order_profit_per_order) AS minimum_profit,
    MAX(order_profit_per_order) AS maximum_profit,
    AVG(order_profit_per_order) AS average_profit,

    MIN(order_item_quantity) AS minimum_quantity,
    MAX(order_item_quantity) AS maximum_quantity,

    MIN(real_day_for_shipping) AS minimum_shipping_days,
    MAX(real_day_for_shipping) AS maximum_shipping_days,

    MIN(scheduled_day_for_shipment) AS minimum_scheduled_days,
    MAX(scheduled_day_for_shipment) AS maximum_scheduled_days

FROM stg_orders;

-- checking for negative profits 
SELECT
    COUNT(*) AS negative_profit_records,
    MIN(order_profit_per_order) AS lowest_profit
FROM stg_orders
WHERE order_profit_per_order < 0;

-- checking for any values that are not numerical
SELECT
    COUNT(*) AS total_records,

    SUM(CASE
        WHEN TRIM(sales) REGEXP '^[+-]?[0-9]+([.][0-9]+)?$'
        THEN 0 ELSE 1
    END) AS invalid_sales,

    SUM(CASE
        WHEN TRIM(order_profit_per_order) REGEXP '^[+-]?[0-9]+([.][0-9]+)?$'
        THEN 0 ELSE 1
    END) AS invalid_profit,

    SUM(CASE
        WHEN TRIM(order_item_quantity) REGEXP '^[+-]?[0-9]+$'
        THEN 0 ELSE 1
    END) AS invalid_quantity,

    SUM(CASE
        WHEN TRIM(real_day_for_shipping) REGEXP '^[+-]?[0-9]+$'
        THEN 0 ELSE 1
    END) AS invalid_actual_shipping,

    SUM(CASE
        WHEN TRIM(scheduled_day_for_shipment) REGEXP '^[+-]?[0-9]+$'
        THEN 0 ELSE 1
    END) AS invalid_scheduled_shipping,

    SUM(CASE
        WHEN TRIM(late_delivery_risk) REGEXP '^[+-]?[0-9]+$'
        THEN 0 ELSE 1
    END) AS invalid_late_risk

FROM stg_orders;

-- checking for negative values in shipments
SELECT
    real_day_for_shipping,
    scheduled_day_for_shipment,
    COUNT(*) AS total_records
FROM stg_orders
GROUP BY
    real_day_for_shipping,
    scheduled_day_for_shipment
ORDER BY
    real_day_for_shipping,
    scheduled_day_for_shipment;
    
    -- Calculating delivery performance
    SELECT
    CASE
        WHEN CAST(real_day_for_shipping AS SIGNED)
             > CAST(scheduled_day_for_shipment AS SIGNED)
            THEN 'Late'

        WHEN CAST(real_day_for_shipping AS SIGNED)
             = CAST(scheduled_day_for_shipment AS SIGNED)
            THEN 'On Time'

        ELSE 'Early'
    END AS delivery_timing,

    COUNT(*) AS total_records

FROM stg_orders

GROUP BY delivery_timing
ORDER BY total_records DESC;

-- Compare recorded delivery status against
-- a status independently calculated from shipping durations.
-- Cancelled shipments are retained as a separate recorded status.

SELECT
    delivery_status,

    CASE
        WHEN CAST(real_day_for_shipping AS SIGNED)
             > CAST(scheduled_day_for_shipment AS SIGNED)
            THEN 'Late'

        WHEN CAST(real_day_for_shipping AS SIGNED)
             = CAST(scheduled_day_for_shipment AS SIGNED)
            THEN 'On Time'

        ELSE 'Early'
    END AS calculated_status,

    COUNT(*) AS total_records

FROM stg_orders

GROUP BY
    delivery_status,
    calculated_status

ORDER BY
    delivery_status,
    calculated_status;
    
    -- check the late risk flag 
SELECT 
late_delivery_risk,
COUNT(*) AS total_records
FROM stg_orders
GROUP BY late_delivery_risk
ORDER BY late_delivery_risk;

-- comparing late delivery risk flag with delivery status to check for actual late deliveries 
SELECT
    delivery_status,
    late_delivery_risk,
    COUNT(*) AS total_records
FROM stg_orders
GROUP BY delivery_status, late_delivery_risk
ORDER BY delivery_status, late_delivery_risk;

-- checking other categorical values
SELECT 
    order_region,
    COUNT(*) AS total_records
FROM stg_orders
GROUP BY order_region
ORDER BY total_records DESC;

-- checking for whitespaces in the order_region column
SELECT
    CONCAT('[', order_region, ']') AS region_label,
    LENGTH(order_region) AS character_length,
    COUNT(*) AS total_records
FROM stg_orders
GROUP BY order_region
ORDER BY region_label;

-- assessing product categories
SELECT
    category_name,
    COUNT(*) AS total_records
FROM stg_orders
GROUP BY category_name
ORDER BY total_records DESC;

-- assessing departments 
SELECT
    department_name,
    COUNT(*) AS total_records
FROM stg_orders
GROUP BY department_name
ORDER BY total_records DESC;

-- assessing customer_segment
SELECT
    customer_segment,
    COUNT(*) AS total_records
FROM stg_orders
GROUP BY customer_segment
ORDER BY total_records DESC;

-- assessing the shipping mode
SELECT
    shipping_mode,
    COUNT(*) AS total_records
FROM stg_orders
GROUP BY shipping_mode
ORDER BY total_records DESC;


-- checking the financial columns
SELECT
    MIN(CAST(sales AS DECIMAL(12,2))) AS min_sales,
    MAX(CAST(sales AS DECIMAL(12,2))) AS max_sales,
    AVG(CAST(sales AS DECIMAL(12,2))) AS avg_sales,

    MIN(CAST(order_Item_product_price AS DECIMAL(12,2))) AS min_product_price,
    MAX(CAST(order_Item_product_price AS DECIMAL(12,2))) AS max_product_price,
    AVG(CAST(order_Item_product_price AS DECIMAL(12,2))) AS avg_product_price,

    MIN(CAST(order_Item_total AS DECIMAL(12,2))) AS min_item_total,
    MAX(CAST(order_Item_total AS DECIMAL(12,2))) AS max_item_total,
    AVG(CAST(order_Item_total AS DECIMAL(12,2))) AS avg_item_total,

    MIN(CAST(order_Item_discount AS DECIMAL(12,2))) AS min_discount,
    MAX(CAST(order_Item_discount AS DECIMAL(12,2))) AS max_discount,
    AVG(CAST(order_Item_discount AS DECIMAL(12,2))) AS avg_discount,

    MIN(CAST(order_Item_discount_rate AS DECIMAL(12,4))) AS min_discount_rate,
    MAX(CAST(order_Item_discount_rate AS DECIMAL(12,4))) AS max_discount_rate,
    AVG(CAST(order_Item_discount_rate AS DECIMAL(12,4))) AS avg_discount_rate,

    MIN(CAST(order_Item_profit_ratio AS DECIMAL(12,4))) AS min_profit_ratio,
    MAX(CAST(order_Item_profit_ratio AS DECIMAL(12,4))) AS max_profit_ratio,
    AVG(CAST(order_Item_profit_ratio AS DECIMAL(12,4))) AS avg_profit_ratio,

    MIN(CAST(order_profit_per_order AS DECIMAL(12,2))) AS min_order_profit,
    MAX(CAST(order_profit_per_order AS DECIMAL(12,2))) AS max_order_profit,
    AVG(CAST(order_profit_per_order AS DECIMAL(12,2))) AS avg_order_profit,

    MIN(CAST(benefit_per_order AS DECIMAL(12,2))) AS min_benefit,
    MAX(CAST(benefit_per_order AS DECIMAL(12,2))) AS max_benefit,
    AVG(CAST(benefit_per_order AS DECIMAL(12,2))) AS avg_benefit,

    MIN(CAST(sales_per_customer AS DECIMAL(12,2))) AS min_sales_per_customer,
    MAX(CAST(sales_per_customer AS DECIMAL(12,2))) AS max_sales_per_customer,
    AVG(CAST(sales_per_customer AS DECIMAL(12,2))) AS avg_sales_per_customer

FROM stg_orders;

-- checking for duplicates in financial measures
SELECT
    COUNT(*) AS total_records,

    SUM(
        CASE
            WHEN CAST(benefit_per_order AS DECIMAL(12,2))
               = CAST(order_profit_per_order AS DECIMAL(12,2))
            THEN 0 ELSE 1
        END
    ) AS profit_column_mismatches,

    SUM(
        CASE
            WHEN CAST(sales_per_customer AS DECIMAL(12,2))
               = CAST(order_Item_total AS DECIMAL(12,2))
            THEN 0 ELSE 1
        END
    ) AS sales_column_mismatches,

    MIN(CAST(order_profit_per_order AS DECIMAL(12,2)))
        AS minimum_order_profit,

    SUM(
        CASE
            WHEN CAST(order_profit_per_order AS DECIMAL(12,2)) < 0
            THEN 1 ELSE 0
        END
    ) AS negative_profit_records

FROM stg_orders;

-- checking for the five high losses
SELECT
    order_Id,
    order_Item_Id,
    product_name,
    category_name,
    department_name,
    sales,
    order_Item_discount,
    order_Item_discount_rate,
    order_Item_product_price,
    order_profit_per_order
FROM stg_orders
ORDER BY CAST(order_profit_per_order AS DECIMAL(12,2)) ASC
LIMIT 5;

-- investigating whether the losses are on the whole order or just one item 
SELECT
    order_Id,
    order_Item_Id,
    product_name,
    order_Item_product_price,
    order_Item_quantity,
    order_Item_discount,
    order_Item_discount_rate,
    sales,
    order_Item_total,
    order_profit_per_order
FROM stg_orders
WHERE order_Id = '68859';

-- investigating the profit ratio to find out how the profit is calculated 
SELECT
    order_Id,
    order_Item_Id,
    product_name,
    sales,
    order_Item_total,
    order_profit_per_order,
    order_Item_profit_ratio,

    ROUND(
        CAST(order_profit_per_order AS DECIMAL(12,4))
        / NULLIF(CAST(sales AS DECIMAL(12,4)), 0),
        4
    ) AS calculated_profit_ratio

FROM stg_orders
WHERE order_Id = '68859';

-- investigating if the ratio formula cuts across all the data in the dataset
SELECT
    COUNT(*) AS total_records,

    SUM(
        CASE
            WHEN ROUND(
                CAST(order_profit_per_order AS DECIMAL(12,4))
                / NULLIF(CAST(order_Item_total AS DECIMAL(12,4)), 0),
                2
            ) = ROUND(
                CAST(order_Item_profit_ratio AS DECIMAL(12,4)),
                2
            )
            THEN 0
            ELSE 1
        END
    ) AS ratio_mismatches

FROM stg_orders
WHERE CAST(order_Item_total AS DECIMAL(12,4)) <> 0;

-- checking how the dates are stored 
SELECT
    order_date,
    shipping_date
FROM stg_orders
LIMIT 10;

-- checking for missing or incorrect date formats
SELECT
    COUNT(*) AS total_records,

    SUM(
        CASE
            WHEN STR_TO_DATE(order_date, '%m/%d/%Y %H:%i') IS NULL
            THEN 1 ELSE 0
        END
    ) AS invalid_order_dates,

    SUM(
        CASE
            WHEN STR_TO_DATE(shipping_date, '%m/%d/%Y %H:%i') IS NULL
            THEN 1 ELSE 0
        END
    ) AS invalid_shipping_dates

FROM stg_orders;