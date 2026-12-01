CREATE SCHEMA IF NOT EXISTS dw;


CREATE TABLE IF NOT EXISTS dw.dim_data (
    data_id DATE PRIMARY KEY,
    dia SMALLINT NOT NULL,
    mes SMALLINT NOT NULL,
    nome_mes VARCHAR(20) NOT NULL,
    trimestre SMALLINT NOT NULL,
    semestre SMALLINT NOT NULL,
    ano SMALLINT NOT NULL,
    dia_semana VARCHAR(20) NOT NULL,
    fim_de_semana BOOLEAN NOT NULL
);


CREATE TABLE IF NOT EXISTS dw.dim_produto (
    produto_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    produto_origem_id INTEGER NOT NULL UNIQUE,
    nome VARCHAR(150) NOT NULL,
    codigo VARCHAR(50),
    categoria VARCHAR(100),
    subcategoria VARCHAR(100),
    cor VARCHAR(50),
    tamanho VARCHAR(20),
    preco_lista NUMERIC(19,4),
    custo_atual NUMERIC(19,4),
    atualizado_em TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE IF NOT EXISTS dw.dim_cliente (
    cliente_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cliente_origem_id INTEGER NOT NULL UNIQUE,
    nome VARCHAR(200),
    tipo_cliente VARCHAR(30) NOT NULL,
    empresa VARCHAR(200),
    atualizado_em TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE IF NOT EXISTS dw.dim_territorio (
    territorio_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    territorio_origem_id INTEGER NOT NULL UNIQUE,
    nome VARCHAR(100) NOT NULL,
    pais_codigo VARCHAR(10),
    regiao VARCHAR(100),
    atualizado_em TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE IF NOT EXISTS dw.dim_vendedor (
    vendedor_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    vendedor_origem_id INTEGER NOT NULL UNIQUE,
    nome VARCHAR(200),
    cargo VARCHAR(100),
    meta_vendas NUMERIC(19,4),
    bonus NUMERIC(19,4),
    percentual_comissao NUMERIC(10,6),
    atualizado_em TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE IF NOT EXISTS dw.dim_promocao (
    promocao_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    promocao_origem_id INTEGER NOT NULL UNIQUE,
    descricao VARCHAR(200),
    tipo VARCHAR(100),
    categoria VARCHAR(100),
    percentual_desconto NUMERIC(10,6),
    data_inicio DATE,
    data_fim DATE,
    quantidade_minima INTEGER,
    quantidade_maxima INTEGER,
    atualizado_em TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE IF NOT EXISTS dw.dim_envio (
    envio_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    envio_origem_id INTEGER NOT NULL UNIQUE,
    metodo VARCHAR(100) NOT NULL,
    custo_base NUMERIC(19,4),
    taxa_envio NUMERIC(19,4),
    atualizado_em TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE IF NOT EXISTS dw.dim_canal (
    canal_id SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    venda_online BOOLEAN NOT NULL UNIQUE,
    descricao VARCHAR(50) NOT NULL
);