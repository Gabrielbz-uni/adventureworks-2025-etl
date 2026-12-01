from contextlib import closing
from datetime import timedelta
from psycopg2.extras import execute_values

from conexoes import conectar_sqlserver, conectar_postgres


COLUNAS = """
    pedido_origem_id, item_origem_id,
    data_pedido_id, data_prevista_id, data_envio_id,
    produto_id, cliente_id, territorio_id,
    vendedor_id, promocao_id, envio_id, canal_id,
    quantidade, preco_unitario, percentual_desconto,
    receita_bruta, valor_desconto, receita_liquida,
    custo_unitario, modificado_origem_em
"""

CONSULTA_ORIGEM = """
    SELECT
        d.SalesOrderID,
        d.SalesOrderDetailID,
        CAST(h.OrderDate AS DATE),
        CAST(h.DueDate AS DATE),
        CAST(h.ShipDate AS DATE),
        d.ProductID,
        h.CustomerID,
        h.TerritoryID,
        h.SalesPersonID,
        d.SpecialOfferID,
        h.ShipMethodID,
        h.OnlineOrderFlag,
        d.OrderQty,
        d.UnitPrice,
        d.UnitPriceDiscount,

        CAST(d.OrderQty * d.UnitPrice
            AS DECIMAL(24,4)),

        CAST(d.OrderQty * d.UnitPrice *
            d.UnitPriceDiscount AS DECIMAL(24,4)),

        CAST(d.LineTotal AS DECIMAL(24,6)),

        c.StandardCost,

        GREATEST(
            d.ModifiedDate,
            h.ModifiedDate,
            c.ModifiedDate
        )

    FROM Sales.SalesOrderDetail d

    INNER JOIN Sales.SalesOrderHeader h
        ON d.SalesOrderID = h.SalesOrderID

    OUTER APPLY (
        SELECT TOP (1)
            p.StandardCost,
            p.ModifiedDate

        FROM Production.ProductCostHistory p

        WHERE p.ProductID = d.ProductID
          AND p.StartDate <= h.OrderDate
          AND (
              p.EndDate >= h.OrderDate
              OR p.EndDate IS NULL
          )

        ORDER BY p.StartDate DESC
    ) c
"""


def mapa_dimensao(destino, tabela, origem_id, dw_id):

    with destino.cursor() as cursor:

        cursor.execute(f"""
            SELECT {origem_id}, {dw_id}
            FROM dw.{tabela}
        """)

        return dict(cursor.fetchall())


def carregar_fato(
    origem, destino, marca_anterior, limite
):

    mapas = [

        mapa_dimensao(
            destino, "dim_produto",
            "produto_origem_id", "produto_id"
        ),

        mapa_dimensao(
            destino, "dim_cliente",
            "cliente_origem_id", "cliente_id"
        ),

        mapa_dimensao(
            destino, "dim_territorio",
            "territorio_origem_id", "territorio_id"
        ),

        mapa_dimensao(
            destino, "dim_vendedor",
            "vendedor_origem_id", "vendedor_id"
        ),

        mapa_dimensao(
            destino, "dim_promocao",
            "promocao_origem_id", "promocao_id"
        ),

        mapa_dimensao(
            destino, "dim_envio",
            "envio_origem_id", "envio_id"
        ),

        mapa_dimensao(
            destino, "dim_canal",
            "venda_online", "canal_id"
        )
    ]

    consulta = CONSULTA_ORIGEM + """
        WHERE d.ModifiedDate <= ?
          AND h.ModifiedDate <= ?
          AND (
              c.ModifiedDate IS NULL
              OR c.ModifiedDate <= ?
          )
    """

    parametros = [limite, limite, limite]

    if marca_anterior is not None:

        inicio = marca_anterior - timedelta(minutes=5)

        consulta += """
            AND (
                d.ModifiedDate >= ?
                OR h.ModifiedDate >= ?

                OR EXISTS (
                    SELECT 1
                    FROM Production.ProductCostHistory pc
                    WHERE pc.ProductID = d.ProductID
                      AND pc.ModifiedDate >= ?
                      AND pc.ModifiedDate <= ?
                )
            )
        """

        parametros.extend([
            inicio, inicio, inicio, limite
        ])

    colunas = [
        campo.strip()
        for campo in COLUNAS.split(",")
    ]

    atributos = colunas[2:]

    atualizacoes = ", ".join(
        f"{campo} = EXCLUDED.{campo}"
        for campo in atributos
    )

    atual = ", ".join(
        f"t.{campo}" for campo in atributos
    )

    novo = ", ".join(
        f"EXCLUDED.{campo}" for campo in atributos
    )

    sql_destino = f"""
        INSERT INTO dw.fato_vendas AS t (
            {COLUNAS}
        )
        VALUES %s

        ON CONFLICT (
            pedido_origem_id,
            item_origem_id
        )

        DO UPDATE SET
            {atualizacoes},
            carregado_em = CURRENT_TIMESTAMP

        WHERE ({atual})
            IS DISTINCT FROM ({novo})

        RETURNING OLD.item_origem_id IS NULL
    """

    resultado = {
        "extraidos": 0,
        "inseridos": 0,
        "atualizados": 0,
        "ignorados": 0
    }

    with closing(origem.cursor()) as cursor_origem:

        cursor_origem.execute(
            consulta, *parametros
        )

        while True:

            lote = cursor_origem.fetchmany(5000)

            if not lote:
                break

            registros = []

            for linha in lote:

                chaves = tuple(
                    mapa[valor]
                    if valor is not None else None

                    for mapa, valor in zip(
                        mapas, linha[5:12]
                    )
                )

                registro = (
                    tuple(linha[:5])
                    + chaves
                    + tuple(linha[12:])
                )

                registros.append(registro)

            with destino.cursor() as cursor:

                alteracoes = execute_values(
                    cursor,
                    sql_destino,
                    registros,
                    page_size=1000,
                    fetch=True
                )

            inseridos = sum(
                1 for linha in alteracoes if linha[0]
            )

            atualizados = len(alteracoes) - inseridos

            resultado["extraidos"] += len(registros)

            resultado["inseridos"] += inseridos

            resultado["atualizados"] += atualizados

            resultado["ignorados"] += (
                len(registros) - len(alteracoes)
            )

            print(
                "Registros processados:",
                resultado["extraidos"]
            )

    print("[OK] fato_vendas:", resultado)

    return resultado


if __name__ == "__main__":

    print("Iniciando teste da tabela fato...")

    with closing(conectar_sqlserver()) as origem:

        with closing(conectar_postgres()) as destino:

            try:

                with closing(origem.cursor()) as cursor:

                    cursor.execute("SELECT GETDATE()")
                    limite = cursor.fetchone()[0]

                carregar_fato(
                    origem,
                    destino,
                    None,
                    limite
                )

                with destino.cursor() as cursor:

                    cursor.execute("""
                        SELECT
                            COUNT(*),
                            COUNT(DISTINCT pedido_origem_id),
                            SUM(quantidade),
                            SUM(receita_liquida),
                            COUNT(custo_unitario),
                            COUNT(*) - COUNT(custo_unitario)
                        FROM dw.fato_vendas
                    """)

                    dados = cursor.fetchone()

                    print("\nVALIDACAO DA CARGA")
                    print("Total de itens:", dados[0])
                    print("Total de pedidos:", dados[1])
                    print("Unidades vendidas:", dados[2])
                    print("Receita liquida:", dados[3])
                    print("Com custo historico:", dados[4])
                    print("Sem custo historico:", dados[5])

            finally:

                destino.rollback()

                print(
                    "\nTeste encerrado. "
                    "Transacao revertida."
                )