-- Order 1 and customer 1 are fixed test rows for rollback and commit.
BEGIN;
SELECT order_id, status FROM orders WHERE order_id = 1;
INSERT INTO orders (customer_id, status, notes)
VALUES (1, 'new', 'временный тест');
UPDATE orders SET status = 'paid' WHERE order_id = 1;
DELETE FROM order_items
WHERE order_id = 1
  AND product_id = (
      SELECT MIN(product_id)
      FROM order_items
      WHERE order_id = 1
  );
SELECT order_id, status FROM orders WHERE order_id = 1;
-- Отмена показывает, что тестовые изменения не сохраняются.
ROLLBACK;
SELECT order_id, status FROM orders WHERE order_id = 1;
SELECT COUNT(*) AS temporary_orders
FROM orders
WHERE notes = 'временный тест';

BEGIN;
UPDATE customers SET phone = '+77010000999' WHERE customer_id = 1;
COMMIT;
SELECT customer_id, phone FROM customers WHERE customer_id = 1;

-- These commands stay commented so the normal run succeeds; run each separately to capture its constraint error.
-- INSERT INTO products (category_id, product_name, price) VALUES (1, 'Bad price', -1);
-- INSERT INTO orders (customer_id, status) VALUES (999999, 'new');
