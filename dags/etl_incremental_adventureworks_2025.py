"""Pipeline academica AdventureWorks 2025 (Airflow 3)."""
from contextlib import closing
from datetime import datetime

import pendulum
from airflow.sdk import dag, task, get_current_context

DAG_ID = "etl_incremental_adventureworks_2025"
PROCESSO = "etl_adventureworks"


def registrar_falha(context):
    """Preserva a marca incremental e registra falha, sem expor credenciais."""
    from conexoes import conectar_postgres

    run_id = context["run_id"]
    with closing(conectar_postgres()) as destino, destino:
        with destino.cursor() as cursor:
            cursor.execute("""
                UPDATE etl.etl_auditoria
                SET status = 'FALHA', fim_execucao = CURRENT_TIMESTAMP,
                    mensagem_erro = 'Falha na DAG; consultar logs da tarefa.'
                WHERE dag_id = %s AND run_id = %s AND status = 'EM_EXECUCAO'
            """, (DAG_ID, run_id))


def marcas(estado):
    anterior = estado["anterior"]
    return (
        datetime.fromisoformat(anterior) if anterior else None,
        datetime.fromisoformat(estado["limite"]),
    )


def registrar_etapa(destino, estado, etapa, resultados):
    from psycopg2.extras import Json

    totais = {k: 0 for k in ("extraidos", "inseridos", "atualizados", "ignorados")}
    for r in resultados.values():
        for chave in totais:
            totais[chave] += r.get(chave, r.get("inseridos", 0) if chave == "extraidos" else 0)
    with destino.cursor() as cursor:
        cursor.execute("""
            UPDATE etl.etl_auditoria
            SET registros_extraidos = registros_extraidos + %s,
                registros_inseridos = registros_inseridos + %s,
                registros_atualizados = registros_atualizados + %s,
                registros_ignorados = registros_ignorados + %s,
                detalhes = COALESCE(detalhes, '{}'::jsonb) || %s::jsonb
            WHERE dag_id = %s AND run_id = %s AND status = 'EM_EXECUCAO'
        """, (totais["extraidos"], totais["inseridos"], totais["atualizados"],
              totais["ignorados"], Json({etapa: resultados}), DAG_ID, estado["run_id"]))
        if cursor.rowcount != 1:
            raise RuntimeError("Auditoria da execucao nao encontrada.")


@dag(
    dag_id=DAG_ID,
    description="ETL completa e incremental do AdventureWorks 2025",
    start_date=pendulum.datetime(2026, 11, 29, tz="America/Sao_Paulo"),
    schedule=None,
    catchup=False,
    max_active_runs=1,
    default_args={"owner": "etl", "retries": 0},
    on_failure_callback=registrar_falha,
    tags=["adventureworks", "etl", "incremental"],
)
def pipeline():
    @task
    def validar_conexoes():
        from conexoes import conectar_sqlserver, conectar_postgres

        with closing(conectar_sqlserver(usar_airflow=True)) as origem:
            with closing(origem.cursor()) as cursor:
                cursor.execute("SELECT DB_NAME()")
                if cursor.fetchone()[0] != "AdventureWorks2025":
                    raise RuntimeError("Banco de origem incorreto.")
        with closing(conectar_postgres(usar_airflow=True)) as destino:
            with destino.cursor() as cursor:
                cursor.execute("SELECT current_database()")
                if cursor.fetchone()[0] != "dw_adventureworks":
                    raise RuntimeError("Banco de destino incorreto.")
        print("Airflow Connections validadas: mssql_adventureworks e postgres_dw.")

    @task
    def iniciar_execucao():
        from conexoes import conectar_sqlserver, conectar_postgres

        run_id = get_current_context()["run_id"]
        with closing(conectar_sqlserver(usar_airflow=True)) as origem:
            with closing(origem.cursor()) as cursor:
                cursor.execute("SELECT GETDATE()")
                limite = cursor.fetchone()[0]
        with closing(conectar_postgres(usar_airflow=True)) as destino, destino:
            with destino.cursor() as cursor:
                cursor.execute("""
                    SELECT ultima_marca_origem FROM etl.etl_controle
                    WHERE processo = %s
                """, (PROCESSO,))
                linha = cursor.fetchone()
                if linha is None:
                    raise RuntimeError("Controle incremental nao inicializado.")
                anterior = linha[0]
                if anterior is not None and limite < anterior:
                    raise RuntimeError("Relogio da origem anterior a marca incremental.")
                tipo = "COMPLETA" if anterior is None else "INCREMENTAL"
                cursor.execute("""
                    INSERT INTO etl.etl_auditoria
                        (dag_id, run_id, tipo_carga, status, marca_anterior, marca_limite)
                    VALUES (%s, %s, %s, 'EM_EXECUCAO', %s, %s)
                """, (DAG_ID, run_id, tipo, anterior, limite))
        print(f"Tipo de carga: {tipo}; marca anterior: {anterior}; limite: {limite}")
        return {"run_id": run_id, "tipo": tipo,
                "anterior": anterior.isoformat() if anterior else None,
                "limite": limite.isoformat()}

    @task
    def carregar_dimensoes(estado):
        from conexoes import conectar_sqlserver, conectar_postgres
        from dimensoes import carregar_dimensoes as carregar

        anterior, limite = marcas(estado)
        with closing(conectar_sqlserver(usar_airflow=True)) as origem:
            with closing(conectar_postgres(usar_airflow=True)) as destino, destino:
                resultados = carregar(origem, destino, anterior, limite)
                registrar_etapa(destino, estado, "dimensoes", resultados)
        return resultados

    @task
    def carregar_fato_vendas(estado):
        from conexoes import conectar_sqlserver, conectar_postgres
        from fato_vendas import carregar_fato

        anterior, limite = marcas(estado)
        with closing(conectar_sqlserver(usar_airflow=True)) as origem:
            with closing(conectar_postgres(usar_airflow=True)) as destino, destino:
                resultado = carregar_fato(origem, destino, anterior, limite)
                registrar_etapa(destino, estado, "fato", {"fato_vendas": resultado})
        return resultado

    @task
    def validar_data_warehouse(estado):
        from conexoes import conectar_sqlserver, conectar_postgres
        from psycopg2.extras import Json

        # Reconciliacao integral: executar sem alteracoes concorrentes na origem.
        with closing(conectar_sqlserver(usar_airflow=True)) as origem:
            with closing(origem.cursor()) as cursor:
                cursor.execute("""
                    SELECT COUNT(*), COUNT(DISTINCT d.SalesOrderID),
                           SUM(d.OrderQty),
                           SUM(CAST(d.OrderQty * d.UnitPrice AS DECIMAL(24,4))),
                           SUM(CAST(d.OrderQty * d.UnitPrice * d.UnitPriceDiscount AS DECIMAL(24,4))),
                           SUM(CAST(d.LineTotal AS DECIMAL(24,6))),
                           COUNT(c.StandardCost)
                    FROM Sales.SalesOrderDetail d
                    JOIN Sales.SalesOrderHeader h ON h.SalesOrderID = d.SalesOrderID
                    OUTER APPLY (
                        SELECT TOP (1) p.StandardCost
                        FROM Production.ProductCostHistory p
                        WHERE p.ProductID = d.ProductID
                          AND p.StartDate <= h.OrderDate
                          AND (p.EndDate >= h.OrderDate OR p.EndDate IS NULL)
                        ORDER BY p.StartDate DESC
                    ) c
                """)
                esperado = tuple(cursor.fetchone())
        with closing(conectar_postgres(usar_airflow=True)) as destino, destino:
            with destino.cursor() as cursor:
                cursor.execute("""
                    SELECT COUNT(*), COUNT(DISTINCT pedido_origem_id), SUM(quantidade),
                           SUM(receita_bruta), SUM(valor_desconto), SUM(receita_liquida),
                           COUNT(custo_unitario)
                    FROM dw.fato_vendas
                """)
                obtido = tuple(cursor.fetchone())
                campos = ("itens", "pedidos", "unidades", "receita_bruta",
                          "descontos", "receita_liquida", "com_custo_historico")
                relatorio = {}
                for campo, a, b in zip(campos, esperado, obtido):
                    print(f"{campo}: origem={a} destino={b}")
                    relatorio[campo] = {"origem": str(a), "destino": str(b), "ok": a == b}
                if esperado != obtido:
                    raise RuntimeError("Divergencia na reconciliacao; marca nao avancada.")
                cursor.execute("""
                    UPDATE etl.etl_auditoria
                    SET detalhes = COALESCE(detalhes, '{}'::jsonb) || %s::jsonb
                    WHERE dag_id = %s AND run_id = %s AND status = 'EM_EXECUCAO'
                """, (Json({"validacao": relatorio}), DAG_ID, estado["run_id"]))
                if cursor.rowcount != 1:
                    raise RuntimeError("Auditoria nao encontrada na validacao.")
        print("Reconciliacao concluida com sucesso.")
        return True

    @task
    def finalizar_auditoria(estado, validacao):
        from conexoes import conectar_postgres

        if validacao is not True:
            raise RuntimeError("Carga nao validada.")
        anterior, limite = marcas(estado)
        # Marca e status de sucesso confirmados juntos na mesma transacao.
        with closing(conectar_postgres(usar_airflow=True)) as destino, destino:
            with destino.cursor() as cursor:
                cursor.execute("""
                    UPDATE etl.etl_controle
                    SET ultima_marca_origem = %s, ultima_execucao = CURRENT_TIMESTAMP,
                        atualizado_em = CURRENT_TIMESTAMP
                    WHERE processo = %s AND ultima_marca_origem IS NOT DISTINCT FROM %s
                """, (limite, PROCESSO, anterior))
                if cursor.rowcount != 1:
                    raise RuntimeError("Marca incremental alterada por outra execucao.")
                cursor.execute("""
                    UPDATE etl.etl_auditoria
                    SET status = 'SUCESSO', fim_execucao = CURRENT_TIMESTAMP
                    WHERE dag_id = %s AND run_id = %s AND status = 'EM_EXECUCAO'
                """, (DAG_ID, estado["run_id"]))
                if cursor.rowcount != 1:
                    raise RuntimeError("Auditoria nao encontrada na finalizacao.")
        print(f"Carga {estado['tipo']} concluida. Nova marca: {limite}")

    conexoes = validar_conexoes()
    estado = iniciar_execucao()
    dimensoes = carregar_dimensoes(estado)
    fato = carregar_fato_vendas(estado)
    validacao = validar_data_warehouse(estado)
    fim = finalizar_auditoria(estado, validacao)
    conexoes >> estado >> dimensoes >> fato >> validacao >> fim


pipeline()
