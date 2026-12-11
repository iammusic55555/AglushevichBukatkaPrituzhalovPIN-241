# dbt и DuckDB

dbt читает исходный CSV из SeaweedFS и сохраняет результаты как Parquet.
Модели `staging` и `quarantine` записываются в бакет `staging`, витрина
`listings` и четыре таблицы метрик — в бакет `mart`. Результаты хранятся
в каталоге `airbnb_amsterdam_listings/source_ingested_on=<дата>/`.

Airflow запускает `dbt build` после успешного выполнения `ingest_raw` за ту же
логическую дату. Для снимка ЛР № 8 включите даги `ingest_raw` и `build_airbnb`
после запуска Docker Compose. Они запланированы на 23 октября 2026 года.

Для ручной сборки после загрузки raw и просмотра графа выполните из корня проекта:

```bash
uv run --env-file .env dbt build --project-dir dbt --profiles-dir dbt --vars '{"source_ingested_on": "2026-10-23"}'
uv run --env-file .env dbt docs generate --project-dir dbt --profiles-dir dbt --vars '{"source_ingested_on": "2026-10-23"}'
uv run --env-file .env dbt docs serve --project-dir dbt --profiles-dir dbt --port 8081
```

Документация доступна по адресу http://localhost:8081.
