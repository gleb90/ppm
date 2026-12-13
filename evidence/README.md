# Evidence

- `queries.txt` — результаты всех 10 SELECT на основной базе.
- `transactions.txt` — INSERT/UPDATE/DELETE, состояние до и после ROLLBACK, отдельный COMMIT.
- `constraint_negative_price.txt`, `constraint_foreign_key.txt` — фактические сообщения PostgreSQL для CHECK и FK.
- `index_plans_full.txt`, `index_measurements.txt`, `index_plans.md` — планы до/после индексов и три замера на каждую конфигурацию.
- `backup_restore.txt` — количества строк после восстановления дампа.
- `requirements_review.md` — сверка с техническим заданием.
- `audit_*.txt` — результаты повторного запуска на временных пустых базах.
- `index_measurements.sql` — сценарий повторных замеров.
