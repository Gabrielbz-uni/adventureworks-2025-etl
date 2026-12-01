import os
import sys
from urllib.parse import quote

usuario = quote(
    os.environ["AIRFLOW_DB_USER"],
    safe=""
)

senha = quote(
    os.environ["AIRFLOW_DB_PASSWORD"],
    safe=""
)

uri = (
    f"postgresql+psycopg2://{usuario}:{senha}"
    "@airflow-db:5432/airflow"
)

sys.stdout.write(uri)