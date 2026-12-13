# Итоговый проект PostgreSQL: Интернет-магазин

**Тема:** Интернет-магазин  
**Автор:** Шаманаев Глеб  
**Группа:** 8-ТИС  
**СУБД:** PostgreSQL 18.7

## 1. Описание проекта
База данных нужна для хранения информации интернет-магазина. В ней хранятся покупатели, категории, товары и заказы. Сотрудник магазина может добавлять товары и записывать заказы. В каждом заказе указано, кто его сделал и какие товары купил. По базе можно посмотреть покупки и найти покупателей без заказов.

### Бизнес-правила
1. У каждого товара есть одна категория.
2. У каждого заказа есть покупатель.
3. Количество товара в заказе должно быть больше нуля.
4. Цена товара не может быть отрицательной.
5. Email покупателя должен быть уникальным.
6. Покупатель может ещё не иметь заказов.

## 2. Файлы проекта

| Файл или папка | Что в нём находится |
| --- | --- |
| `README.md` | Описание проекта и инструкция запуска |
| `er_diagram.png` | Диаграмма таблиц |
| `01_schema.sql` | Создание пяти таблиц и ограничений |
| `02_seed.sql` | Примеры данных, всего 106 строк |
| `03_queries.sql` | Десять SELECT-запросов |
| `04_checks.sql` | Проверки INSERT, UPDATE, DELETE, COMMIT и ROLLBACK |
| `05_indexes.sql` | Проверка двух индексов на тестовой базе |
| `backup.dump` | Резервная копия базы |
| `evidence/` | Результаты запросов и проверок |

Таблицы: `customers`, `categories`, `products`, `orders`, `order_items`. Между заказами и товарами связь «многие ко многим» сделана через `order_items`.

## 3. Как запустить проект

Откройте PowerShell в папке проекта. Для первого запуска создайте пустую базу и запустите команды по порядку:

```powershell
createdb -h localhost -U postgres shop_db
psql -h localhost -U postgres -d shop_db -v ON_ERROR_STOP=1 -f 01_schema.sql
psql -h localhost -U postgres -d shop_db -v ON_ERROR_STOP=1 -f 02_seed.sql
psql -h localhost -U postgres -d shop_db -v ON_ERROR_STOP=1 -f 03_queries.sql
psql -h localhost -U postgres -d shop_db -v ON_ERROR_STOP=1 -f 04_checks.sql
```

`01_schema.sql` создаёт таблицы, `02_seed.sql` добавляет данные. Следующие файлы выполняют запросы и показывают работу транзакций. Результаты запуска находятся в `evidence/queries.txt` и `evidence/transactions.txt`.

Для повторного запуска используйте новую пустую базу. Файл схемы удаляет старые таблицы проекта, а файл с данными добавляет строки.

## 4. Проверка индексов

Эксперимент уже выполнен в отдельной базе `shop_index_test`. В неё добавлено 20 000 тестовых заказов. Один и тот же запрос запускался три раза до и после создания индексов.

Для повтора создайте новую пустую тестовую базу и запустите:

```powershell
createdb -h localhost -U postgres shop_index_test
psql -h localhost -U postgres -d shop_index_test -v ON_ERROR_STOP=1 -f 01_schema.sql
psql -h localhost -U postgres -d shop_index_test -v ON_ERROR_STOP=1 -f 02_seed.sql
psql -h localhost -U postgres -d shop_index_test -v ON_ERROR_STOP=1 -f 05_indexes.sql
psql -h localhost -U postgres -d shop_index_test -v ON_ERROR_STOP=1 -f evidence/index_measurements.sql
```

| Результат | До индексов | После индексов |
| --- | --- | --- |
| План PostgreSQL | Seq Scan | Index Scan по дате |
| Медиана времени | 0.873 мс | 0.150 мс |

Планы и замеры находятся в `evidence/index_plans.md`, `evidence/index_plans_full.txt` и `evidence/index_measurements.txt`.

## 5. Резервная копия

Файл `backup.dump` создан и восстановлен в отдельную базу `shop_restore`. Чтобы повторить восстановление, создайте новую пустую базу и выполните:

```powershell
createdb -h localhost -U postgres shop_restore
pg_restore -h localhost -U postgres -d shop_restore backup.dump
psql -h localhost -U postgres -d shop_restore -c "SELECT 'customers', count(*) FROM customers UNION ALL SELECT 'categories', count(*) FROM categories UNION ALL SELECT 'products', count(*) FROM products UNION ALL SELECT 'orders', count(*) FROM orders UNION ALL SELECT 'order_items', count(*) FROM order_items;"
```

После восстановления проверены количества строк: 10 покупателей, 6 категорий, 30 товаров, 20 заказов и 40 строк заказов. Результат сохранён в `evidence/backup_restore.txt`. Пароль от PostgreSQL в папку проекта не добавляется.
