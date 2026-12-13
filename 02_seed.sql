-- The final customer has no orders so the LEFT JOIN query returns a row.
INSERT INTO customers (first_name, last_name, email, phone) VALUES
    ('Amina', 'Sadykova', 'amina@example.test', '+77010000001'),
    ('Timur', 'Nurgali', 'timur@example.test', NULL),
    ('Dana', 'Kim', 'dana@example.test', '+77010000003'),
    ('Arman', 'Omarov', 'arman@example.test', '+77010000004'),
    ('Aliya', 'Bek', 'aliya@example.test', NULL),
    ('Miras', 'Suleimen', 'miras@example.test', '+77010000006'),
    ('Sara', 'Lee', 'sara@example.test', '+77010000007'),
    ('Nurlan', 'Aitov', 'nurlan@example.test', '+77010000008'),
    ('Madina', 'Kassym', 'madina@example.test', '+77010000009'),
    ('Test', 'NoOrders', 'noorders@example.test', NULL);

INSERT INTO categories (category_name, description) VALUES
    ('Electronics', 'Devices and accessories'),
    ('Books', 'Printed books'),
    ('Home', 'Home goods'),
    ('Sports', 'Sports equipment'),
    ('Office', 'Office supplies'),
    ('Toys', 'Games and toys');

-- Product 30 has no description for the NULL and CASE query.
INSERT INTO products (category_id, product_name, description, price, stock_quantity)
SELECT ((series_number - 1) % 6) + 1,
       (ARRAY['Premium', 'Compact', 'Wireless', 'Classic', 'Everyday', 'Pro'])[
           ((series_number - 1) % 6) + 1
       ] || ' ' ||
       (ARRAY['Headphones', 'Keyboard', 'Lamp', 'Notebook', 'Bottle', 'Speaker'])[
           ((series_number - 1) % 6) + 1
       ] || ' ' || series_number,
       CASE WHEN series_number = 30 THEN NULL
            ELSE 'Fictional product model ' || series_number
       END,
       (500 + series_number * 137)::numeric(10, 2),
       (series_number * 3) % 40
FROM generate_series(1, 30) AS generated_products(series_number);

INSERT INTO orders (customer_id, order_date, status, notes)
SELECT ((series_number - 1) % 9) + 1,
       timestamp '2026-01-01 10:00:00' + series_number * interval '3 days',
       (ARRAY['new', 'paid', 'shipped', 'completed', 'cancelled'])[
           ((series_number - 1) % 5) + 1
       ],
       CASE WHEN series_number = 1 THEN NULL
            ELSE 'Demo order ' || series_number
       END
FROM generate_series(1, 20) AS generated_orders(series_number);

INSERT INTO order_items (order_id, product_id, quantity, unit_price)
SELECT customer_order.order_id,
       ((customer_order.order_id * 2 + item_number - 2) % 30) + 1,
       1 + ((customer_order.order_id + item_number) % 4),
       product.price
FROM orders AS customer_order
CROSS JOIN generate_series(1, 2) AS item_numbers(item_number)
JOIN products AS product
    ON product.product_id = ((customer_order.order_id * 2 + item_number - 2) % 30) + 1;
