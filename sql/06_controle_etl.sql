CREATE SCHEMA IF NOT EXISTS etl;

CREATE TABLE IF NOT EXISTS etl.etl_controle (
    processo VARCHAR(100) PRIMARY KEY,
    ultima_marca_origem TIMESTAMP,
    ultima_execucao TIMESTAMPTZ,
    atualizado_em TIMESTAMPTZ
        DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS etl.etl_auditoria (
    auditoria_id BIGINT
        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    dag_id VARCHAR(200) NOT NULL,
    run_id VARCHAR(250) NOT NULL,

    tipo_carga VARCHAR(20) NOT NULL,

    inicio_execucao TIMESTAMPTZ
        NOT NULL DEFAULT CURRENT_TIMESTAMP,

    fim_execucao TIMESTAMPTZ,

    status VARCHAR(20) NOT NULL,

    marca_anterior TIMESTAMP,
    marca_limite TIMESTAMP,

    registros_extraidos BIGINT DEFAULT 0,
    registros_inseridos BIGINT DEFAULT 0,
    registros_atualizados BIGINT DEFAULT 0,
    registros_ignorados BIGINT DEFAULT 0,

    detalhes JSONB,
    mensagem_erro TEXT,

    CONSTRAINT uq_execucao
        UNIQUE (dag_id, run_id),

    CONSTRAINT ck_tipo_carga
        CHECK (tipo_carga IN (
            'COMPLETA',
            'INCREMENTAL'
        )),

    CONSTRAINT ck_status_etl
        CHECK (status IN (
            'EM_EXECUCAO',
            'SUCESSO',
            'FALHA'
        ))
);

INSERT INTO etl.etl_controle (
    processo,
    ultima_marca_origem
)
VALUES (
    'etl_adventureworks',
    NULL
)
ON CONFLICT (processo) DO NOTHING;