CREATE TABLE IF NOT EXISTS dw.fato_vendas (

    
    pedido_origem_id INTEGER NOT NULL,
    item_origem_id INTEGER NOT NULL,

    
    data_pedido_id DATE NOT NULL,
    data_prevista_id DATE NOT NULL,
    data_envio_id DATE,
    produto_id INTEGER NOT NULL,
    cliente_id INTEGER NOT NULL,
    territorio_id INTEGER,
    vendedor_id INTEGER,
    promocao_id INTEGER NOT NULL,
    envio_id INTEGER NOT NULL,
    canal_id SMALLINT NOT NULL,

   
    quantidade INTEGER NOT NULL,
    preco_unitario NUMERIC(19,4) NOT NULL,
    percentual_desconto NUMERIC(10,6) NOT NULL,
    receita_bruta NUMERIC(24,4) NOT NULL,
    valor_desconto NUMERIC(24,4) NOT NULL,
    receita_liquida NUMERIC(24,6) NOT NULL,

   
    custo_unitario NUMERIC(19,4),

    custo_total NUMERIC(24,4)
        GENERATED ALWAYS AS (
            quantidade * custo_unitario
        ) STORED,

    lucro_bruto NUMERIC(24,6)
        GENERATED ALWAYS AS (
            receita_liquida -
            (quantidade * custo_unitario)
        ) STORED,

    modificado_origem_em TIMESTAMP NOT NULL,
    carregado_em TIMESTAMPTZ
        NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_fato_vendas
        PRIMARY KEY (
            pedido_origem_id,
            item_origem_id
        ),

    CONSTRAINT fk_fato_data_pedido
        FOREIGN KEY (data_pedido_id)
        REFERENCES dw.dim_data(data_id),

    CONSTRAINT fk_fato_data_prevista
        FOREIGN KEY (data_prevista_id)
        REFERENCES dw.dim_data(data_id),

    CONSTRAINT fk_fato_data_envio
        FOREIGN KEY (data_envio_id)
        REFERENCES dw.dim_data(data_id),

    CONSTRAINT fk_fato_produto
        FOREIGN KEY (produto_id)
        REFERENCES dw.dim_produto(produto_id),

    CONSTRAINT fk_fato_cliente
        FOREIGN KEY (cliente_id)
        REFERENCES dw.dim_cliente(cliente_id),

    CONSTRAINT fk_fato_territorio
        FOREIGN KEY (territorio_id)
        REFERENCES dw.dim_territorio(territorio_id),

    CONSTRAINT fk_fato_vendedor
        FOREIGN KEY (vendedor_id)
        REFERENCES dw.dim_vendedor(vendedor_id),

    CONSTRAINT fk_fato_promocao
        FOREIGN KEY (promocao_id)
        REFERENCES dw.dim_promocao(promocao_id),

    CONSTRAINT fk_fato_envio
        FOREIGN KEY (envio_id)
        REFERENCES dw.dim_envio(envio_id),

    CONSTRAINT fk_fato_canal
        FOREIGN KEY (canal_id)
        REFERENCES dw.dim_canal(canal_id),

    CONSTRAINT ck_fato_quantidade
        CHECK (quantidade > 0),

    CONSTRAINT ck_fato_desconto
        CHECK (percentual_desconto BETWEEN 0 AND 1),

    CONSTRAINT ck_fato_preco
        CHECK (preco_unitario >= 0),

    CONSTRAINT ck_fato_custo
        CHECK (custo_unitario >= 0)
);

CREATE INDEX IF NOT EXISTS idx_fato_data
ON dw.fato_vendas(data_pedido_id);

CREATE INDEX IF NOT EXISTS idx_fato_produto
ON dw.fato_vendas(produto_id);

CREATE INDEX IF NOT EXISTS idx_fato_cliente
ON dw.fato_vendas(cliente_id);

CREATE INDEX IF NOT EXISTS idx_fato_territorio
ON dw.fato_vendas(territorio_id);

CREATE INDEX IF NOT EXISTS idx_fato_vendedor
ON dw.fato_vendas(vendedor_id);

CREATE INDEX IF NOT EXISTS idx_fato_promocao
ON dw.fato_vendas(promocao_id);

CREATE INDEX IF NOT EXISTS idx_fato_envio
ON dw.fato_vendas(envio_id);

CREATE INDEX IF NOT EXISTS idx_fato_canal
ON dw.fato_vendas(canal_id);