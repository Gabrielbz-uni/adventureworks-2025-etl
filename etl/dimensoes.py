from contextlib import closing
from datetime import timedelta
from psycopg2.extras import execute_values

from conexoes import conectar_sqlserver, conectar_postgres


\DIMENSOES = {
    "dim_produto": (
        """
        produto_origem_id, nome, codigo, categoria,
        subcategoria, cor, tamanho, preco_lista, custo_atual
        """,
        """
        SELECT
            p.ProductID,
            p.Name,
            p.ProductNumber,
            c.Name,
            s.Name,
            p.Color,
            p.Size,
            p.ListPrice,
            p.StandardCost,
            GREATEST(
                p.ModifiedDate,
                s.ModifiedDate,
                c.ModifiedDate
            )
        FROM Production.Product p
        LEFT JOIN Production.ProductSubcategory s
            ON p.ProductSubcategoryID = s.ProductSubcategoryID
        LEFT JOIN Production.ProductCategory c
            ON s.ProductCategoryID = c.ProductCategoryID
        """
    ),

    "dim_cliente": (
        """
        cliente_origem_id, nome, tipo_cliente, empresa
        """,
        """
        SELECT
            c.CustomerID,
            COALESCE(
                s.Name,
                NULLIF(CONCAT_WS(' ', p.FirstName,
                    p.MiddleName, p.LastName), '')
            ),
            CASE
                WHEN c.StoreID IS NOT NULL THEN 'Empresa'
                ELSE 'Pessoa fisica'
            END,
            s.Name,
            GREATEST(
                c.ModifiedDate,
                p.ModifiedDate,
                s.ModifiedDate
            )
        FROM Sales.Customer c
        LEFT JOIN Person.Person p
            ON c.PersonID = p.BusinessEntityID
        LEFT JOIN Sales.Store s
            ON c.StoreID = s.BusinessEntityID
        """
    ),

    "dim_territorio": (
        """
        territorio_origem_id, nome, pais_codigo, regiao
        """,
        """
        SELECT
            TerritoryID,
            Name,
            CountryRegionCode,
            [Group],
            ModifiedDate
        FROM Sales.SalesTerritory
        """
    ),

    "dim_vendedor": (
        """
        vendedor_origem_id, nome, cargo, meta_vendas,
        bonus, percentual_comissao
        """,
        """
        SELECT
            s.BusinessEntityID,
            CONCAT_WS(' ', p.FirstName,
                p.MiddleName, p.LastName),
            e.JobTitle,
            s.SalesQuota,
            s.Bonus,
            s.CommissionPct,
            GREATEST(
                s.ModifiedDate,
                p.ModifiedDate,
                e.ModifiedDate
            )
        FROM Sales.SalesPerson s
        INNER JOIN Person.Person p
            ON s.BusinessEntityID = p.BusinessEntityID
        INNER JOIN HumanResources.Employee e
            ON s.BusinessEntityID = e.BusinessEntityID
        """
    ),

    "dim_promocao": (
        """
        promocao_origem_id, descricao, tipo, categoria,
        percentual_desconto, data_inicio, data_fim,
        quantidade_minima, quantidade_maxima
        """,
        """
        SELECT
            SpecialOfferID,
            Description,
            Type,
            Category,
            DiscountPct,
            CAST(StartDate AS DATE),
            CAST(EndDate AS DATE),
            MinQty,
            MaxQty,
            ModifiedDate
        FROM Sales.SpecialOffer
        """
    ),

    "dim_envio": (
        """
        envio_origem_id, metodo, custo_base, taxa_envio
        """,
        """
        SELECT
            ShipMethodID,
            Name,
            ShipBase,
            ShipRate,
            ModifiedDate
        FROM Purchasing.ShipMethod
        """
    )
}


def carregar_dimensao(
    origem, destino, tabela, campos,
    consulta, marca_anterior, limite
):
    colunas = [
        campo.strip()
        for campo in campos.split(",")
    ]

    chave = colunas[0]
    atributos = colunas[1:]
    lista_colunas = ", ".join(colunas)

    sql_origem = f"""
        WITH dados ({lista_colunas}, modificado) AS (
            {consulta}
        )
        SELECT *
        FROM dados
        WHERE modificado <= ?
    """

    parametros = [limite]

    if marca_anterior is not None:
        sql_origem += " AND modificado >= ?"
        parametros.append(
            marca_anterior - timedelta(minutes=5)
        )

    with closing(origem.cursor()) as cursor:
        cursor.execute(sql_origem, *parametros)

        registros = [
            tuple(linha)[:-1]
            for linha in cursor.fetchall()
        ]

    if not registros:
        resultado = {
            "extraidos": 0,
            "inseridos": 0,
            "atualizados": 0,
            "ignorados": 0
        }

        print(f"[OK] {tabela}: {resultado}")
        return resultado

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
        INSERT INTO dw.{tabela} AS t
            ({lista_colunas})
        VALUES %s

        ON CONFLICT ({chave})
        DO UPDATE SET
            {atualizacoes},
            atualizado_em = CURRENT_TIMESTAMP

        WHERE ({atual})
            IS DISTINCT FROM ({novo})

        RETURNING OLD.{chave} IS NULL
    """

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

    resultado = {
        "extraidos": len(registros),
        "inseridos": inseridos,
        "atualizados": atualizados,
        "ignorados": len(registros) - len(alteracoes)
    }

    print(f"[OK] {tabela}: {resultado}")

    return resultado


def carregar_dim_data(origem, destino):

    with closing(origem.cursor()) as cursor:
        cursor.execute("""
            SELECT
                MIN(CAST(v.data AS DATE)),
                MAX(CAST(v.data AS DATE))
            FROM Sales.SalesOrderHeader h
            CROSS APPLY (
                VALUES
                    (h.OrderDate),
                    (h.DueDate),
                    (h.ShipDate)
            ) v(data)
        """)

        inicio, fim = cursor.fetchone()

    if inicio is None or fim is None:
        return 0

    meses = [
        "Janeiro", "Fevereiro", "Marco",
        "Abril", "Maio", "Junho",
        "Julho", "Agosto", "Setembro",
        "Outubro", "Novembro", "Dezembro"
    ]

    dias = [
        "Segunda-feira", "Terca-feira",
        "Quarta-feira", "Quinta-feira",
        "Sexta-feira", "Sabado", "Domingo"
    ]

    with destino.cursor() as cursor:
        cursor.execute("SELECT data_id FROM dw.dim_data")
        existentes = {
            linha[0] for linha in cursor.fetchall()
        }

    registros = []
    data = inicio

    while data <= fim:

        if data not in existentes:
            registros.append((
                data,
                data.day,
                data.month,
                meses[data.month - 1],
                (data.month - 1) // 3 + 1,
                (data.month - 1) // 6 + 1,
                data.year,
                dias[data.weekday()],
                data.weekday() >= 5
            ))

        data += timedelta(days=1)

    if not registros:
        print("[OK] dim_data: nenhuma nova data")
        return 0

    with destino.cursor() as cursor:
        inseridos = execute_values(
            cursor,
            """
            INSERT INTO dw.dim_data (
                data_id, dia, mes, nome_mes,
                trimestre, semestre, ano,
                dia_semana, fim_de_semana
            )
            VALUES %s
            ON CONFLICT (data_id) DO NOTHING
            RETURNING data_id
            """,
            registros,
            page_size=1000,
            fetch=True
        )

    print(f"[OK] dim_data: {len(inseridos)} inseridos")

    return len(inseridos)


def carregar_dim_canal(destino):

    with destino.cursor() as cursor:
        cursor.execute("""
            INSERT INTO dw.dim_canal (
                venda_online,
                descricao
            )
            VALUES
                (TRUE, 'Online'),
                (FALSE, 'Nao online')
            ON CONFLICT (venda_online) DO NOTHING
        """)

        inseridos = cursor.rowcount

    print(f"[OK] dim_canal: {inseridos} inseridos")

    return inseridos


def carregar_dimensoes(
    origem, destino, marca_anterior, limite
):
    resultados = {}

    resultados["dim_data"] = {
        "inseridos": carregar_dim_data(origem, destino)
    }

    resultados["dim_canal"] = {
        "inseridos": carregar_dim_canal(destino)
    }

    for tabela, configuracao in DIMENSOES.items():

        campos, consulta = configuracao

        resultados[tabela] = carregar_dimensao(
            origem,
            destino,
            tabela,
            campos,
            consulta,
            marca_anterior,
            limite
        )

    return resultados


if __name__ == "__main__":

    print("Iniciando carga das dimensoes...")

    with closing(conectar_sqlserver()) as origem:
        with closing(conectar_postgres()) as destino:

            with destino.cursor() as cursor:
                cursor.execute("""
                    SELECT ultima_marca_origem
                    FROM etl.etl_controle
                    WHERE processo = 'etl_adventureworks'
                """)

                marca = cursor.fetchone()[0]

            if marca is not None:
                raise RuntimeError(
                    "Utilize a pipeline incremental do Airflow."
                )

            with closing(origem.cursor()) as cursor:
                cursor.execute("SELECT GETDATE()")
                limite = cursor.fetchone()[0]

            carregar_dimensoes(
                origem,
                destino,
                None,
                limite
            )

            destino.commit()

    print("Carga das dimensoes concluida com sucesso!")