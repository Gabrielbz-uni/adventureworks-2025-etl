--1
SELECT
    ROUND(SUM(receita_bruta), 2) AS receita_bruta
FROM dw.fato_vendas;

-- KPI 02

SELECT
    ROUND(SUM(receita_liquida), 2) AS receita_liquida
FROM dw.fato_vendas;

-- KPI 03

SELECT
    ROUND(SUM(valor_desconto), 2) AS total_descontos,
    ROUND(
        SUM(valor_desconto) * 100.0 /
        NULLIF(SUM(receita_bruta), 0), 2
    ) AS percentual_desconto
FROM dw.fato_vendas;

-- KPI 04

SELECT
    ROUND(SUM(receita_liquida), 2) AS receita_com_custo,
    ROUND(SUM(custo_total), 2) AS custo_total,
    ROUND(SUM(lucro_bruto), 2) AS lucro_bruto
FROM dw.fato_vendas
WHERE custo_unitario IS NOT NULL;

-- KPI 05

SELECT
    ROUND(
        SUM(lucro_bruto) * 100.0 /
        NULLIF(SUM(receita_liquida), 0), 2
    ) AS margem_lucro_percentual
FROM dw.fato_vendas
WHERE custo_unitario IS NOT NULL;

-- KPI 06

SELECT
    ROUND(
        SUM(receita_liquida) /
        NULLIF(COUNT(DISTINCT pedido_origem_id), 0),
        2
    ) AS ticket_medio
FROM dw.fato_vendas;

-- KPI 07

SELECT
    COUNT(DISTINCT pedido_origem_id) AS total_pedidos
FROM dw.fato_vendas;

-- KPI 08

SELECT
    SUM(quantidade) AS unidades_vendidas
FROM dw.fato_vendas;

-- KPI 09

SELECT
    COUNT(DISTINCT cliente_id) AS clientes_compradores
FROM dw.fato_vendas;

-- KPI 10

WITH clientes AS (
    SELECT
        cliente_id,
        COUNT(DISTINCT pedido_origem_id) AS pedidos
    FROM dw.fato_vendas
    WHERE cliente_id IS NOT NULL
    GROUP BY cliente_id
)
SELECT
    COUNT(*) AS clientes_compradores,

    COUNT(*) FILTER (
        WHERE pedidos > 1
    ) AS clientes_recorrentes,

    ROUND(
        COUNT(*) FILTER (WHERE pedidos > 1)
        * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS taxa_recorrencia_percentual

FROM clientes;

-- KPI 11

SELECT
    p.categoria,
    SUM(f.quantidade) AS unidades_vendidas,
    ROUND(SUM(f.receita_liquida), 2) AS receita_liquida,
    ROUND(
        SUM(f.receita_liquida) * 100.0 /
        NULLIF(
            (SELECT SUM(receita_liquida)
             FROM dw.fato_vendas), 0
        ), 2
    ) AS participacao_percentual
FROM dw.fato_vendas f
JOIN dw.dim_produto p
    ON f.produto_id = p.produto_id
GROUP BY p.categoria
ORDER BY receita_liquida DESC;

-- KPI 12

SELECT
    t.nome AS territorio,
    t.pais_codigo,
    t.regiao,
    COUNT(DISTINCT f.pedido_origem_id) AS pedidos,
    ROUND(SUM(f.receita_liquida), 2) AS receita_liquida
FROM dw.fato_vendas f
JOIN dw.dim_territorio t
    ON f.territorio_id = t.territorio_id
GROUP BY
    t.nome,
    t.pais_codigo,
    t.regiao
ORDER BY receita_liquida DESC;

-- KPI 13

SELECT
    v.vendedor_origem_id,
    v.nome AS vendedor,
    COUNT(DISTINCT f.pedido_origem_id) AS pedidos,
    SUM(f.quantidade) AS unidades_vendidas,
    ROUND(SUM(f.receita_liquida), 2) AS receita_liquida,
    ROUND(
        SUM(f.receita_liquida) /
        NULLIF(COUNT(DISTINCT f.pedido_origem_id), 0),
        2
    ) AS ticket_medio
FROM dw.fato_vendas f
JOIN dw.dim_vendedor v
    ON f.vendedor_id = v.vendedor_id
WHERE v.vendedor_origem_id IS NOT NULL
GROUP BY v.vendedor_origem_id, v.nome
ORDER BY receita_liquida DESC;

-- KPI 14

SELECT
    c.descricao AS canal,
    COUNT(DISTINCT f.pedido_origem_id) AS pedidos,
    SUM(f.quantidade) AS unidades_vendidas,
    ROUND(SUM(f.receita_liquida), 2) AS receita_liquida,
    ROUND(
        SUM(f.receita_liquida) * 100.0 /
        NULLIF(
            (SELECT SUM(receita_liquida)
             FROM dw.fato_vendas), 0
        ), 2
    ) AS participacao_percentual
FROM dw.fato_vendas f
JOIN dw.dim_canal c
    ON f.canal_id = c.canal_id
GROUP BY c.descricao
ORDER BY receita_liquida DESC;

-- KPI 15

WITH pedidos AS (
    SELECT
        pedido_origem_id,
        MAX(data_envio_id) AS data_envio,
        MAX(data_prevista_id) AS data_prevista
    FROM dw.fato_vendas
    GROUP BY pedido_origem_id
)
SELECT
    COUNT(*) AS pedidos_enviados,

    COUNT(*) FILTER (
        WHERE data_envio <= data_prevista
    ) AS dentro_prazo,

    COUNT(*) FILTER (
        WHERE data_envio > data_prevista
    ) AS fora_prazo,

    ROUND(
        COUNT(*) FILTER (
            WHERE data_envio <= data_prevista
        ) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS percentual_dentro_prazo

FROM pedidos
WHERE data_envio IS NOT NULL
  AND data_prevista IS NOT NULL;