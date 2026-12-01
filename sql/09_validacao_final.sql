
SELECT
    COUNT(*) AS total_itens,
    COUNT(DISTINCT SalesOrderID) AS total_pedidos,
    SUM(OrderQty) AS unidades_vendidas,
    ROUND(SUM(CAST(OrderQty * UnitPrice
        AS DECIMAL(19,4))), 2) AS receita_bruta,
    ROUND(SUM(CAST(OrderQty * UnitPrice *
        UnitPriceDiscount AS DECIMAL(19,4))), 2)
        AS descontos,
    ROUND(SUM(LineTotal), 2) AS receita_liquida
FROM AdventureWorks2025.Sales.SalesOrderDetail;


SELECT
    COUNT(*) AS total_itens,
    COUNT(DISTINCT pedido_origem_id) AS total_pedidos,
    SUM(quantidade) AS unidades_vendidas,
    ROUND(SUM(receita_bruta), 2) AS receita_bruta,
    ROUND(SUM(valor_desconto), 2) AS descontos,
    ROUND(SUM(receita_liquida), 2) AS receita_liquida
FROM dw.fato_vendas;


SELECT COUNT(*) AS total_duplicidades
FROM (
    SELECT
        pedido_origem_id,
        item_origem_id
    FROM dw.fato_vendas
    GROUP BY
        pedido_origem_id,
        item_origem_id
    HAVING COUNT(*) > 1
) duplicidades;


SELECT
    conname AS restricao,
    convalidated AS validada
FROM pg_constraint
WHERE conrelid = 'dw.fato_vendas'::regclass
  AND contype = 'f'
ORDER BY conname;
