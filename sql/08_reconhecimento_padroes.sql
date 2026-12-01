
SELECT
    d.ano,
    COUNT(DISTINCT f.pedido_origem_id) AS pedidos,
    SUM(f.quantidade) AS unidades_vendidas,
    ROUND(SUM(f.receita_liquida), 2) AS receita_liquida
FROM dw.fato_vendas f
JOIN dw.dim_data d
    ON f.data_pedido_id = d.data_id
GROUP BY d.ano
ORDER BY d.ano;


SELECT
    d.mes,
    d.nome_mes,
    COUNT(DISTINCT f.pedido_origem_id) AS pedidos,
    ROUND(SUM(f.receita_liquida), 2) AS receita_liquida
FROM dw.fato_vendas f
JOIN dw.dim_data d
    ON f.data_pedido_id = d.data_id
WHERE d.ano IN (2023, 2024)
GROUP BY d.mes, d.nome_mes
ORDER BY receita_liquida DESC;


SELECT
    c.cliente_origem_id,
    c.nome,
    c.tipo_cliente,
    COUNT(DISTINCT f.pedido_origem_id) AS pedidos,
    ROUND(SUM(f.receita_liquida), 2) AS receita_liquida,
    ROUND(
        SUM(f.receita_liquida) * 100.0 /
        NULLIF(
            (SELECT SUM(receita_liquida)
             FROM dw.fato_vendas), 0
        ), 2
    ) AS participacao_percentual
FROM dw.fato_vendas f
JOIN dw.dim_cliente c
    ON f.cliente_id = c.cliente_id
GROUP BY
    c.cliente_origem_id,
    c.nome,
    c.tipo_cliente
ORDER BY receita_liquida DESC
LIMIT 10;


SELECT
    c.descricao AS canal,
    COUNT(DISTINCT f.pedido_origem_id) AS pedidos,
    ROUND(SUM(f.receita_liquida), 2) AS receita_liquida,
    ROUND(
        SUM(f.receita_liquida) /
        NULLIF(COUNT(DISTINCT f.pedido_origem_id), 0),
        2
    ) AS ticket_medio,
    ROUND(
        SUM(f.quantidade)::NUMERIC /
        NULLIF(COUNT(DISTINCT f.pedido_origem_id), 0),
        2
    ) AS unidades_por_pedido
FROM dw.fato_vendas f
JOIN dw.dim_canal c
    ON f.canal_id = c.canal_id
GROUP BY c.descricao
ORDER BY receita_liquida DESC;


SELECT
    p.descricao AS promocao,
    COUNT(*) AS total_itens,
    SUM(f.quantidade) AS unidades_vendidas,
    ROUND(SUM(f.valor_desconto), 2) AS descontos,
    ROUND(SUM(f.receita_liquida), 2) AS receita_liquida,
    ROUND(
        SUM(f.lucro_bruto)
        FILTER (WHERE f.custo_unitario IS NOT NULL),
        2
    ) AS lucro_bruto_conhecido
FROM dw.fato_vendas f
JOIN dw.dim_promocao p
    ON f.promocao_id = p.promocao_id
GROUP BY p.promocao_id, p.descricao
ORDER BY receita_liquida DESC;