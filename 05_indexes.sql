-- Отдельная база сохраняет исходные данные проекта без изменений.
INSERT INTO orders (customer_id, order_date, status, notes)
SELECT ((series_number - 1) % 9) + 1,
       timestamp '2024-01-01' + series_number * interval '1 minute',
       'completed',
       'index benchmark ' || series_number
FROM generate_series(1, 20000) AS generated_orders(series_number);

INSERT INTO order_items (order_id, product_id, quantity, unit_price)
SELECT customer_order.order_id,
       ((customer_order.order_id - 1) % 30) + 1,
       1,
       product.price
FROM orders AS customer_order
JOIN products AS product
    ON product.product_id = ((customer_order.order_id - 1) % 30) + 1
WHERE customer_order.notes LIKE 'index benchmark %';

-- Customer 7 and this one-day range make plan runs comparable.
ANALYZE orders;
EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, customer_id, order_date, status
FROM orders
WHERE customer_id = 7
  AND order_date >= timestamp '2024-01-10'
  AND order_date < timestamp '2024-01-11';

-- Индексы соответствуют фильтрам тестового запроса.
CREATE INDEX idx_orders_customer_id ON orders (customer_id);
CREATE INDEX idx_orders_order_date ON orders (order_date);

ANALYZE orders;
EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, customer_id, order_date, status
FROM orders
WHERE customer_id = 7
  AND order_date >= timestamp '2024-01-10'
  AND order_date < timestamp '2024-01-11';
