import os
import pyodbc
import psycopg2


def _airflow_connection(conn_id):
    from airflow.sdk import Connection

    return Connection.get(conn_id)


def _odbc_value(value):
    return "{" + str(value).replace("}", "}}") + "}"


def conectar_sqlserver(usar_airflow=False):
    if usar_airflow:
        conn = _airflow_connection("mssql_adventureworks")
        host, porta = conn.host, conn.port or 1433
        banco, usuario, senha = conn.schema, conn.login, conn.password
    else:
        host = os.environ["MSSQL_HOST"]
        porta = os.environ["MSSQL_INTERNAL_PORT"]
        banco = os.environ["MSSQL_DATABASE"]
        usuario = os.environ["MSSQL_USER"]
        senha = os.environ["MSSQL_SA_PASSWORD"]

    if not all((host, porta, banco, usuario, senha)):
        raise RuntimeError("Configuracao SQL Server incompleta.")

    return pyodbc.connect(
        "DRIVER={ODBC Driver 18 for SQL Server};"
        f"SERVER={_odbc_value(f'{host},{porta}')};"
        f"DATABASE={_odbc_value(banco)};"
        f"UID={_odbc_value(usuario)};"
        f"PWD={_odbc_value(senha)};"
        "Encrypt=yes;TrustServerCertificate=yes;",
        timeout=15,
    )


def conectar_postgres(usar_airflow=False):
    if usar_airflow:
        conn = _airflow_connection("postgres_dw")
        host, porta = conn.host, conn.port or 5432
        banco, usuario, senha = conn.schema, conn.login, conn.password
    else:
        host = os.environ["POSTGRES_HOST"]
        porta = os.environ["POSTGRES_INTERNAL_PORT"]
        banco = os.environ["POSTGRES_DB"]
        usuario = os.environ["POSTGRES_USER"]
        senha = os.environ["POSTGRES_PASSWORD"]

    if not all((host, porta, banco, usuario, senha)):
        raise RuntimeError("Configuracao PostgreSQL incompleta.")

    return psycopg2.connect(
        host=host, port=porta, database=banco,
        user=usuario, password=senha, connect_timeout=15,
    )
