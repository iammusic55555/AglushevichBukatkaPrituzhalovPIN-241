from datetime import datetime

from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.sensors.external_task import ExternalTaskSensor

with DAG(
    dag_id="build_airbnb",
    description="Обновляет staging, карантин, витрину и метрики.",
    start_date=datetime(2026, 10, 23),
    end_date=datetime(2026, 10, 23),
    schedule="@daily",
    catchup=True,
    tags=["dbt", "airbnb"],
    max_active_runs=1,
) as dag:
    wait_for_listings = ExternalTaskSensor(
        task_id="wait_for_listings",
        external_dag_id="ingest_raw",
        failed_states=["failed"],
        mode="reschedule",
        poke_interval=5,
        timeout=600,
    )

    build = BashOperator(
        task_id="dbt_build",
        cwd="/opt/airflow/project/dbt",
        bash_command=(
            "dbt --log-path /tmp/dbt-airbnb-logs build "
            "--target-path /tmp/dbt-airbnb-target "
            """--vars '{"source_ingested_on": "{{ ds }}"}'"""
        ),
    )

    wait_for_listings >> build
