# dbt-модели

Модели этого проекта материализуются во внешние Parquet-файлы SeaweedFS.

- Файл из `models/staging/` с тегом `staging` записывается как `s3://staging/airbnb_amsterdam_listings/source_ingested_on=<дата>/<model>.parquet`.
- Файлы из `models/marts/` и `models/metrics/` с тегом `mart` записываются как
  `s3://mart/airbnb_amsterdam_listings/source_ingested_on=<дата>/<model>.parquet`.
- Источники raw объявляются в YAML с `external_location`, указывающим на объект или шаблон объектов SeaweedFS.

Пример staging-модели:

```sql
select *
from {{ source('raw', 'airbnb_amsterdam_listings') }}
```

Путь и формат задаются общими настройками [dbt_project.yml](../dbt_project.yml) и макросом
[`external_location`](../macros/external_location.sql). Не добавляйте в модель materialization `table`.
