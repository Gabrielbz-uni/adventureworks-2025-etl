
# AdventureWorks 2025 — Data Warehouse e ETL

## 1. Sobre o projeto

Projeto acadêmico de Engenharia de Dados voltado à
construção de um Data Warehouse utilizando a base
AdventureWorks2025.

O projeto contempla a extração, transformação e carga
dos dados, modelagem dimensional, processamento
incremental, orquestração de tarefas, construção de
indicadores e reconhecimento de padrões de negócio.

## 2. Tecnologias utilizadas

- SQL Server 2025
- AdventureWorks2025
- PostgreSQL 18
- Apache Airflow 3.3.2
- Python 3.13
- Docker Desktop
- Docker Compose
- DBeaver
- Visual Studio Code
- ODBC Driver 18 for SQL Server
- PyODBC
- Psycopg2

## 3. Arquitetura do projeto

SQL Server 2025 (OLTP)
        |
        v
ETL desenvolvido em Python
        |
        v
PostgreSQL 18 (Data Warehouse)
        |
        v
KPIs e análises de negócio

O Apache Airflow é responsável pela orquestração,
execução, monitoramento e auditoria do processo ETL.

## 4. Modelagem dimensional

O Data Warehouse utiliza o modelo Star Schema,
composto por uma tabela fato e oito dimensões.

### Tabela fato

- dw.fato_vendas

### Dimensões

- dw.dim_data
- dw.dim_produto
- dw.dim_cliente
- dw.dim_territorio
- dw.dim_vendedor
- dw.dim_promocao
- dw.dim_envio
- dw.dim_canal

### Tabelas de controle

- etl.etl_controle
- etl.etl_auditoria

A granularidade da tabela fato corresponde a cada
item de um pedido de venda.

## 5. Processo ETL

O processo ETL contempla:

- Carga completa dos dados.
- Carga incremental.
- Identificação de registros modificados.
- Inserção de novos registros.
- Atualização de registros existentes.
- Prevenção de duplicidades.
- Controle temporal das execuções.
- Registro de auditoria.
- Validação dos dados entre origem e destino.

## 6. Apache Airflow

DAG utilizada:

etl_incremental_adventureworks_2025

Tarefas executadas:

1. validar_conexoes
2. iniciar_execucao
3. carregar_dimensoes
4. carregar_fato_vendas
5. validar_data_warehouse
6. finalizar_auditoria

Conexões configuradas:

- mssql_adventureworks (ODBC)
- postgres_dw (PostgreSQL)

## 7. Resultados obtidos

| Indicador | Resultado |
|---|---:|
| Registros na tabela fato | 121.317 |
| Total de pedidos | 31.465 |
| Unidades vendidas | 274.914 |
| Receita bruta | 110.373.889,31 |
| Descontos concedidos | 527.507,93 |
| Receita líquida | 109.846.381,40 |
| Lucro bruto com custo conhecido | 12.551.366,22 |
| Margem de lucro com custo conhecido | 11,43% |
| Ticket médio por pedido | 3.491,07 |
| Clientes compradores | 19.119 |
| Clientes recorrentes | 7.470 |
| Taxa de recorrência | 39,07% |
| Registros duplicados | 0 |
| Chaves estrangeiras validadas | 10 |
| Colunas documentadas | 102 |

## 8. Indicadores de desempenho (KPIs)

Foram desenvolvidos 15 indicadores de negócio:

1. Receita bruta.
2. Receita líquida.
3. Descontos concedidos.
4. Lucro bruto.
5. Margem de lucro bruto.
6. Ticket médio.
7. Total de pedidos.
8. Unidades vendidas.
9. Clientes compradores.
10. Recorrência de clientes.
11. Receita por categoria de produto.
12. Receita por território.
13. Desempenho dos vendedores.
14. Desempenho por canal de vendas.
15. Pedidos enviados dentro do prazo.

## 9. Reconhecimento de padrões

As análises realizadas contemplam:

- Evolução anual das vendas.
- Sazonalidade das receitas.
- Concentração de receita por categoria.
- Identificação dos principais clientes.
- Comparação entre canais de vendas.
- Desempenho das promoções.

## 10. Qualidade dos dados

Foram realizados testes de:

- Conectividade entre os bancos.
- Integridade referencial.
- Comparação de registros entre origem e destino.
- Ausência de duplicidades.
- Atualização incremental de produtos.
- Atualização incremental de vendas.
- Inserção incremental de novos itens.
- Restauração dos valores de teste.
- Validação do dicionário de dados.

Dos 121.317 itens de venda, 121.253 possuem custo
histórico conhecido e 64 não possuem essa informação.

Os indicadores de lucratividade consideram somente
os registros com custo conhecido.

A exclusão dos registros utilizados nos testes foi
realizada manualmente na origem e no destino.

## 11. Dicionário de dados

O dicionário de dados foi implementado diretamente
no PostgreSQL por meio de comentários nas colunas.

- Total de tabelas: 11.
- Total de colunas: 102.
- Colunas documentadas: 102.
- Colunas sem documentação: 0.
- Cobertura da documentação: 100%.

## 12. Organização do projeto

- backups/ : arquivos de backup.
- dags/ : orquestração do Apache Airflow.
- docs/ : documentação e evidências.
- etl/ : scripts Python de extração e carga.
- logs/ : registros de execução.
- plugins/ : extensões do Airflow.
- sql/ : scripts de banco de dados.
- tests/ : arquivos destinados aos testes.
- docker-compose.yml : configuração dos serviços.
- requirements.txt : dependências Python.
- .env.example : modelo de variáveis de ambiente.

## 13. Segurança

As credenciais são mantidas em variáveis de ambiente.

O arquivo .env não deve ser publicado em repositórios
públicos ou compartilhado na entrega.

## 14. Conclusão

O projeto demonstrou a integração entre um banco
transacional e um ambiente analítico, utilizando
processos automatizados de ETL e modelagem dimensional.

Os resultados obtidos permitem analisar indicadores
de vendas, lucratividade, clientes, produtos,
territórios e desempenho comercial, contribuindo
para a tomada de decisões baseada em dados.
