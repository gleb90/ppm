-- 1. Зачем: сравнить цены в заданном диапазоне; LIMIT оставляет пять строк для проверки.
SELECT product.product_name, product.price
FROM products AS product
WHERE product.price BETWEEN 1000 AND 5000
ORDER BY product.price DESC
LIMIT 5;

-- 2. Зачем: найти товары по названию и категории; оба условия ограничивают каталог.
SELECT DISTINCT product.product_name
FROM products AS product
INNER JOIN categories AS category
    ON category.category_id = product.category_id
WHERE product.product_name ILIKE '%wireless%'
  AND category.category_name IN ('Electronics', 'Home');

-- 3. Зачем: проверить описания товаров; CASE выделяет пропущенные значения.
SELECT product.product_name,
       CASE WHEN product.description IS NULL THEN 'описания нет'
            ELSE 'описание есть'
       END AS status
FROM products AS product
ORDER BY product.product_id;

-- 4. Зачем: показать покупателя и товары заказа; JOIN связывает таблицы по ключам.
SELECT customer_order.order_id,
       customer.first_name || ' ' || customer.last_name AS customer,
       product.product_name,
       category.category_name,
       order_item.quantity,
       order_item.unit_price,
       order_item.quantity * order_item.unit_price AS line_total
FROM orders AS customer_order
INNER JOIN customers AS customer
    ON customer.customer_id = customer_order.customer_id
INNER JOIN order_items AS order_item
    ON order_item.order_id = customer_order.order_id
INNER JOIN products AS product
    ON product.product_id = order_item.product_id
INNER JOIN categories AS category
    ON category.category_id = product.category_id
ORDER BY customer_order.order_id
LIMIT 20;

-- 5. Зачем: найти покупателей без заказов; LEFT JOIN сохраняет строки без совпадения.
SELECT customer.customer_id, customer.first_name, customer.last_name
FROM customers AS customer
LEFT JOIN orders AS customer_order
    ON customer_order.customer_id = customer.customer_id
WHERE customer_order.order_id IS NULL;

-- 6. Зачем: сравнить траты покупателей; сумма сначала считается отдельно для каждого заказа.
SELECT customer.customer_id,
       customer.first_name || ' ' || customer.last_name AS customer,
       COUNT(order_totals.order_id) AS order_count,
       COALESCE(SUM(order_totals.total), 0)::numeric(12, 2) AS total_spent,
       COALESCE(AVG(order_totals.total), 0)::numeric(12, 2) AS average_order
FROM customers AS customer
LEFT JOIN (
    SELECT customer_order.order_id,
           customer_order.customer_id,
           COALESCE(SUM(order_item.quantity * order_item.unit_price), 0) AS total
    FROM orders AS customer_order
    LEFT JOIN order_items AS order_item
        ON order_item.order_id = customer_order.order_id
    GROUP BY customer_order.order_id, customer_order.customer_id
) AS order_totals
    ON order_totals.customer_id = customer.customer_id
GROUP BY customer.customer_id, customer.first_name, customer.last_name
ORDER BY total_spent DESC;

-- 7. Зачем: выбрать покупателей с несколькими заказами; HAVING фильтрует группы.
SELECT customer.customer_id,
       customer.first_name || ' ' || customer.last_name AS customer,
       COUNT(*) AS order_count
FROM customers AS customer
INNER JOIN orders AS customer_order
    ON customer_order.customer_id = customer.customer_id
GROUP BY customer.customer_id, customer.first_name, customer.last_name
HAVING COUNT(*) >= 2
ORDER BY order_count DESC;

-- 8. Зачем: сравнить цену товара со средней; подзапрос вычисляет среднее каталога.
SELECT product.product_name, product.price
FROM products AS product
WHERE product.price > (SELECT AVG(price) FROM products)
ORDER BY product.price DESC;

-- 9. Зачем: сравнить выручку категорий; WITH группирует продажи перед сортировкой.
WITH category_totals AS (
    SELECT category.category_id,
           category.category_name,
           COALESCE(SUM(order_item.quantity * order_item.unit_price), 0) AS revenue
    FROM categories AS category
    LEFT JOIN products AS product
        ON product.category_id = category.category_id
    LEFT JOIN order_items AS order_item
        ON order_item.product_id = product.product_id
    GROUP BY category.category_id, category.category_name
)
SELECT category_totals.category_name, category_totals.revenue
FROM category_totals
ORDER BY category_totals.revenue DESC;

-- 10. Зачем: ранжировать товары в категории; оконная функция нумерует каждую группу.
SELECT category.category_name,
       product.product_name,
       product.price,
       ROW_NUMBER() OVER (
           PARTITION BY category.category_id
           ORDER BY product.price DESC
       ) AS price_rank
FROM products AS product
INNER JOIN categories AS category
    ON category.category_id = product.category_id
ORDER BY category.category_name, price_rank;
