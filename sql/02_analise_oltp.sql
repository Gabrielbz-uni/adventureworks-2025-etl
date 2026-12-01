SELECT
    s.name AS esquema,
    t.name AS tabela,
    SUM(p.rows) AS quantidade_registros
FROM sys.tables t
INNER JOIN sys.schemas s
    ON t.schema_id = s.schema_id
INNER JOIN sys.partitions p
    ON t.object_id = p.object_id
WHERE p.index_id IN (0, 1)
GROUP BY
    s.name,
    t.name
ORDER BY
    quantidade_registros DESC;