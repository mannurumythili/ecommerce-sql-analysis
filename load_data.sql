USE ecommerce_analytics;

-- 1. customers
LOAD DATA LOCAL INFILE 'C:/Users/mythi/OneDrive/Desktop/ecommerce_analytics/archive/olist_customers_dataset.csv'
INTO TABLE customers
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 2. sellers
LOAD DATA LOCAL INFILE 'C:/Users/mythi/OneDrive/Desktop/ecommerce_analytics/archive/olist_sellers_dataset.csv'
INTO TABLE sellers
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 3. products (blank numbers become NULL)
LOAD DATA LOCAL INFILE 'C:/Users/mythi/OneDrive/Desktop/ecommerce_analytics/archive/olist_products_dataset.csv'
INTO TABLE products
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(product_id, product_category_name, @nl, @dl, @pq, @w, @l, @h, @wd)
SET product_name_length        = NULLIF(@nl,''),
    product_description_length = NULLIF(@dl,''),
    product_photos_qty         = NULLIF(@pq,''),
    product_weight_g           = NULLIF(@w,''),
    product_length_cm          = NULLIF(@l,''),
    product_height_cm          = NULLIF(@h,''),
    product_width_cm           = NULLIF(@wd,'');

-- 4. category_translation
LOAD DATA LOCAL INFILE 'C:/Users/mythi/OneDrive/Desktop/ecommerce_analytics/archive/product_category_name_translation.csv'
INTO TABLE category_translation
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 5. orders (blank dates become NULL)
LOAD DATA LOCAL INFILE 'C:/Users/mythi/OneDrive/Desktop/ecommerce_analytics/archive/olist_orders_dataset.csv'
INTO TABLE orders
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id, customer_id, order_status, order_purchase_timestamp,
 @approved, @carrier, @delivered, order_estimated_delivery_date)
SET order_approved_at             = NULLIF(@approved,''),
    order_delivered_carrier_date  = NULLIF(@carrier,''),
    order_delivered_customer_date = NULLIF(@delivered,'');

-- 6. order_items
LOAD DATA LOCAL INFILE 'C:/Users/mythi/OneDrive/Desktop/ecommerce_analytics/archive/olist_order_items_dataset.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 7. order_payments
LOAD DATA LOCAL INFILE 'C:/Users/mythi/OneDrive/Desktop/ecommerce_analytics/archive/olist_order_payments_dataset.csv'
INTO TABLE order_payments
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 8. order_reviews
LOAD DATA LOCAL INFILE 'C:/Users/mythi/OneDrive/Desktop/ecommerce_analytics/archive/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;