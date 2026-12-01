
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


## 15. Instalação e configuração do ambiente

### 15.1 Pré-requisitos

Para executar o projeto, são necessárias as seguintes ferramentas:

- Git
- Docker Desktop
- Docker Compose
- DBeaver
- Visual Studio Code
- Backup do banco AdventureWorks2025

### 15.2 Clonagem do repositório

Abra o terminal e execute:

```bash
git clone https://github.com/Gabrielbz-uni/adventureworks-2025-etl.git
cd adventureworks-2025-etl
```

### 15.3 Configuração das variáveis de ambiente

No PowerShell, crie o arquivo de configuração a partir do modelo:

```powershell
Copy-Item .env.example .env
```

Edite o arquivo `.env` e substitua as senhas de exemplo por senhas próprias antes de iniciar os serviços.

O arquivo `.env` contém informações sensíveis e não deve ser publicado no GitHub.

### 15.4 Inicialização do ambiente Docker

Execute:

```bash
docker compose up -d
```

Verifique os serviços:

```bash
docker compose ps
```

O ambiente é composto por quatro serviços:

- sqlserver: banco transacional de origem.
- postgres: banco de destino do Data Warehouse.
- airflow: orquestração da pipeline ETL.
- airflow-db: armazenamento dos metadados do Airflow.


### 15.5 Restauração do banco AdventureWorks2025

Baixe o arquivo AdventureWorks2025.bak disponibilizado pela Microsoft:

https://github.com/Microsoft/sql-server-samples/releases/download/adventureworks/AdventureWorks2025.bak

Crie uma pasta chamada backups na raiz do projeto e coloque o arquivo baixado dentro dela.

O Docker Compose disponibiliza essa pasta no container do SQL Server através do caminho:

/var/opt/mssql/backup/

Abra o DBeaver e configure uma conexão com o SQL Server:

- Host: localhost
- Porta: 14330
- Banco inicial: master
- Usuário: sa
- Senha: definida no arquivo .env

Identifique os nomes lógicos dos arquivos do backup:

```sql
RESTORE FILELISTONLY
FROM DISK = N'/var/opt/mssql/backup/AdventureWorks2025.bak';
```

Em uma instalação nova, execute a restauração:

```sql
RESTORE DATABASE AdventureWorks2025
FROM DISK = N'/var/opt/mssql/backup/AdventureWorks2025.bak'
WITH
    MOVE 'AdventureWorks'
    TO '/var/opt/mssql/data/AdventureWorks2025.mdf',
    MOVE 'AdventureWorks_log'
    TO '/var/opt/mssql/data/AdventureWorks2025_Log.ldf',
    RECOVERY,
    STATS = 10;
```

Caso os nomes lógicos sejam diferentes, ajuste-os conforme o resultado do RESTORE FILELISTONLY.

Após a restauração, valide o banco:

```sql
USE AdventureWorks2025;

SELECT COUNT(*) AS total_pedidos
FROM Sales.SalesOrderHeader;

SELECT COUNT(*) AS total_itens
FROM Sales.SalesOrderDetail;
```

Resultados esperados:

- Total de pedidos: 31.465
- Total de itens de venda: 121.317

Esses resultados confirmam o volume inicial esperado do banco transacional utilizado no projeto.


### 15.6 Criação do Data Warehouse no PostgreSQL

Abra o DBeaver e configure uma conexão com o PostgreSQL:

- Host: localhost
- Porta: 5433
- Banco de dados: dw_adventureworks
- Usuário: definido no arquivo .env
- Senha: definida no arquivo .env

Execute os seguintes scripts da pasta sql, na ordem apresentada:

1. `03_criar_dimensoes.sql` — criação das oito dimensões do modelo estrela.
2. `04_criar_fato_vendas.sql` — criação da tabela fato, relacionamentos e medidas.
3. `06_controle_etl.sql` — criação das tabelas de controle incremental e auditoria.
4. `05_dicionario_dados.sql` — documentação das tabelas e colunas.

Após a execução, o ambiente deverá possuir:

- 8 tabelas dimensionais;
- 1 tabela fato;
- 2 tabelas de controle e auditoria;
- 10 chaves estrangeiras na tabela fato;
- 102 colunas documentadas.

A estrutura utiliza o padrão Star Schema, com granularidade correspondente a cada item de um pedido de venda.

A população das tabelas será realizada posteriormente pela pipeline ETL orquestrada pelo Apache Airflow.


### 15.7 Configuração das conexões do Apache Airflow

Acesse o Apache Airflow pelo navegador:

http://localhost:8080

No menu Administração (Admin), acesse Conexões (Connections).

O projeto utiliza duas conexões para a comunicação entre o banco transacional de origem e o Data Warehouse.

#### Conexão com o SQL Server

- Connection ID: mssql_adventureworks
- Connection Type: ODBC
- Host: sqlserver
- Database/Schema: AdventureWorks2025
- Port: 1433
- Login: sa
- Password: senha definida em MSSQL_SA_PASSWORD no arquivo .env
- Driver: ODBC Driver 18 for SQL Server

#### Conexão com o PostgreSQL

- Connection ID: postgres_dw
- Connection Type: PostgreSQL
- Host: postgres
- Database/Schema: dw_adventureworks
- Port: 5432
- Login: usuário definido em POSTGRES_USER no arquivo .env
- Password: senha definida em POSTGRES_PASSWORD no arquivo .env

Os hosts utilizados correspondem aos nomes dos serviços configurados no Docker Compose.

As portas utilizadas pelo Apache Airflow são internas à rede Docker, não devendo ser confundidas com as portas externas utilizadas pelo DBeaver.

As credenciais reais não devem ser publicadas no GitHub.

A validação das conexões é realizada pela tarefa validar_conexoes, antes do início do processamento ETL.

#### Evidência das conexões configuradas

![Conexões do Apache Airflow](docs/23_airflow_connections.png)

#### Configuração Extra da conexão ODBC

No campo Campos Extra JSON da conexão mssql_adventureworks, inserir:

```json
{
    "Driver": "ODBC Driver 18 for SQL Server",
    "Encrypt": "yes",
    "TrustServerCertificate": "yes"
}
```

Essas configurações permitem a comunicação entre o Apache Airflow e o SQL Server utilizando o driver ODBC 18.

A comunicação utiliza criptografia. A opção TrustServerCertificate permite aceitar o certificado do servidor sem validar sua cadeia de confiança, considerando que o projeto é executado em um ambiente local de desenvolvimento e testes.

Em um ambiente de produção, recomenda-se utilizar certificados válidos e confiáveis.

### 15.8 Execução da pipeline ETL

Após a restauração do banco de origem, a criação do Data Warehouse e a configuração das conexões, acesse o Apache Airflow:

http://localhost:8080

Localize a DAG:

etl_incremental_adventureworks_2025

#### Primeira execução — Carga completa

1. Acesse a DAG no Apache Airflow.
2. Habilite a DAG, caso esteja pausada.
3. Clique em Acionar (Trigger).
4. Acompanhe a execução das tarefas na visualização Graph.
5. Verifique se todas as tarefas foram concluídas com sucesso.

Na primeira execução, a marca temporal inicial da tabela etl.etl_controle deverá estar nula, conforme a inicialização do ambiente.

A pipeline identificará automaticamente a necessidade de realizar a carga completa.

#### Execuções posteriores — Carga incremental

Após a conclusão da carga completa, acione novamente a mesma DAG.

O processo utilizará a última marca temporal registrada para identificar os dados novos ou modificados na origem.

Quando não existirem alterações, os contadores de inserções e atualizações retornarão zero, demonstrando que não foi necessário modificar os registros existentes.

A marca temporal somente será atualizada após a validação bem-sucedida dos dados.

#### Fluxo de execução

1. validar_conexoes
2. iniciar_execucao
3. carregar_dimensoes
4. carregar_fato_vendas
5. validar_data_warehouse
6. finalizar_auditoria

As tarefas possuem dependências sequenciais, garantindo que cada etapa seja executada após a conclusão da anterior.

A DAG está configurada para acionamento manual e permite apenas uma execução ativa por vez.

#### Conferência da auditoria

Execute no PostgreSQL:

```sql
SELECT
    auditoria_id,
    tipo_carga,
    status,
    registros_extraidos,
    registros_inseridos,
    registros_atualizados,
    registros_ignorados
FROM etl.etl_auditoria
ORDER BY auditoria_id DESC;
```

A consulta permite acompanhar o histórico das cargas completas e incrementais, comprovando os resultados do processamento ETL.

## 16. Evidências da implementação

Nesta seção são apresentadas as principais evidências
obtidas durante o desenvolvimento e a validação do projeto.

### 16.1 Modelo multidimensional — Star Schema

Modelo composto por uma tabela fato e oito dimensões,
permitindo análises sob diferentes perspectivas de negócio.

![Star Schema](docs/14_star_schema.png)

### 16.2 Apache Airflow

Ambiente responsável pela orquestração e pelo monitoramento
das etapas de extração, transformação e carga dos dados.

![Apache Airflow](docs/22_airflow_funcionando.png)

### 16.3 Validação da carga completa

Comprovação da execução da carga inicial do Data Warehouse.

![Carga completa](docs/25_validacao_carga_completa.png)

### 16.4 Auditoria das cargas

Registro das execuções completas e incrementais,
permitindo acompanhar os resultados do processamento.

![Auditoria ETL](docs/28_auditoria_cargas_completa_incremental.png)

### 16.5 Indicadores financeiros

Resultados dos indicadores de receita, descontos,
lucro bruto e margem de lucro.

![Indicadores financeiros](docs/48_kpis_financeiros.png)

### 16.6 Indicadores comerciais

Resultados relacionados aos pedidos, ticket médio,
unidades vendidas e recorrência de clientes.

![Indicadores comerciais](docs/49_kpis_comerciais_clientes.png)

### 16.7 Validação dos dados na origem

![Validação SQL Server](docs/60_validacao_final_origem.png)

### 16.8 Validação dos dados no destino

![Validação PostgreSQL](docs/61_validacao_final_destino.png)

### 16.9 Validação de duplicidades

A validação identificou zero registros duplicados
na tabela fato.

![Duplicidades](docs/62_validacao_final_duplicidades.png)

### 16.10 Integridade referencial

As dez chaves estrangeiras da tabela fato foram
validadas com sucesso.

![Integridade referencial](docs/63_validacao_final_integridade.png)

### 16.11 Dicionário de dados

A documentação contempla 102 colunas dos esquemas
dw e etl, representando 100% de cobertura.

![Dicionário de dados](docs/67_validacao_dicionario_dados.png)


### 16.12 Atualização incremental de produtos

Foi realizada uma alteração controlada no cadastro de um
produto no SQL Server para verificar a capacidade da ETL
incremental de identificar registros modificados.

**Alteração no banco de origem:**

![Alteração do produto](docs/32_alteracao_produto_sqlserver.png)

**Atualização no Data Warehouse:**

![Produto atualizado](docs/33_produto_atualizado_postgresql.png)

**Auditoria da execução incremental:**

![Auditoria do produto](docs/34_auditoria_incremental_produto.png)

### 16.13 Atualização incremental de vendas

Foi realizada uma alteração na quantidade de um item de
venda, permitindo validar a atualização dos registros
existentes e o recálculo das medidas financeiras.

**Alteração no SQL Server:**

![Alteração da venda](docs/35_alteracao_venda_sqlserver.png)

**Resultado no PostgreSQL:**

![Venda atualizada](docs/36_venda_atualizada_postgresql.png)

### 16.14 Inserção incremental de novos registros

Foi inserido um novo item de venda no banco transacional
para comprovar a capacidade da pipeline de identificar
e carregar registros novos.

**Inserção na origem:**

![Inserção SQL Server](docs/40_insert_sqlserver.png)

**Novo registro no SQL Server:**

![Novo item na origem](docs/41_novo_item_sqlserver.png)

**Novo registro no Data Warehouse:**

![Novo item no destino](docs/42_novo_item_postgresql.png)

**Auditoria da inserção incremental:**

![Auditoria da inserção](docs/43_auditoria_inserção_incremental.png)

### 16.15 Recuperação dos dados originais

Após a conclusão dos testes, o registro de teste foi
removido manualmente dos bancos de origem e destino,
preservando os valores originais do conjunto de dados.

A exclusão física automática não faz parte da estratégia
incremental implementada, baseada no campo ModifiedDate.

![Exclusão na origem](docs/44_exclusao_teste_sqlserver.png)

![Exclusão no destino](docs/46_exclusao_teste_postgresql.png)

![Validação final](docs/47_validacao_final_dw.png)

Os testes demonstraram que a pipeline é capaz de identificar
novos registros e atualizar registros existentes, mantendo
a consistência dos dados nas situações avaliadas.

