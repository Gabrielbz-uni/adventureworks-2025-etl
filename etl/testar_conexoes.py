from contextlib import closing
from conexoes import conectar_sqlserver, conectar_postgres


def testar_sqlserver():
    with closing(conectar_sqlserver()) as conexao:
        cursor = conexao.cursor()

        cursor.execute("""
            SELECT COUNT(*)
            FROM Sales.SalesOrderDetail
        """)

        total = cursor.fetchone()[0]

        print("[OK] SQL Server conectado")
        print(f"Itens de vendas na origem: {total}")


def testar_postgres():
    with closing(conectar_postgres()) as conexao:
        cursor = conexao.cursor()

        cursor.execute("""
            SELECT COUNT(*)
            FROM information_schema.tables
            WHERE table_schema IN ('dw', 'etl')
              AND table_type = 'BASE TABLE'
        """)

        total = cursor.fetchone()[0]

        print("[OK] PostgreSQL conectado")
        print(f"Tabelas no destino: {total}")


if __name__ == "__main__":
    print("Iniciando testes de conexao...")

    testar_sqlserver()
    testar_postgres()

    print("Todos os testes concluidos com sucesso!")