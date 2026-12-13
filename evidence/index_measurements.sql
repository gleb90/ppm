DROP INDEX idx_orders_customer_id;
DROP INDEX idx_orders_order_date;
ANALYZE orders;

-- Три плана до создания индексов.
EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, customer_id, order_date, status
FROM orders
WHERE customer_id = 7
  AND order_date >= timestamp '2024-01-10'
  AND order_date < timestamp '2024-01-11';

EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, customer_id, order_date, status
FROM orders
WHERE customer_id = 7
  AND order_date >= timestamp '2024-01-10'
  AND order_date < timestamp '2024-01-11';

EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, customer_id, order_date, status
FROM orders
WHERE customer_id = 7
  AND order_date >= timestamp '2024-01-10'
  AND order_date < timestamp '2024-01-11';

CREATE INDEX idx_orders_customer_id ON orders (customer_id);
CREATE INDEX idx_orders_order_date ON orders (order_date);
ANALYZE orders;

-- Три плана после создания индексов.
EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, customer_id, order_date, status
FROM orders
WHERE customer_id = 7
  AND order_date >= timestamp '2024-01-10'
  AND order_date < timestamp '2024-01-11';

EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, customer_id, order_date, status
FROM orders
WHERE customer_id = 7
  AND order_date >= timestamp '2024-01-10'
  AND order_date < timestamp '2024-01-11';

EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, customer_id, order_date, status
FROM orders
WHERE customer_id = 7
  AND order_date >= timestamp '2024-01-10'
  AND order_date < timestamp '2024-01-11';
