SELECT
    table_name AS tabela,
    ordinal_position AS posicao,
    column_name AS coluna,
    data_type AS tipo_dado,
    character_maximum_length AS tamanho,
    numeric_precision AS precisao,
    numeric_scale AS escala,
    is_nullable AS aceita_nulo,
    column_default AS valor_padrao
FROM information_schema.columns
WHERE table_schema = 'dw'
ORDER BY table_name, ordinal_position;


BEGIN;


COMMENT ON TABLE dw.dim_data IS
'Dimensao temporal utilizada nas analises de vendas.';

COMMENT ON COLUMN dw.dim_data.data_id IS
'Chave primaria correspondente a data.';

COMMENT ON COLUMN dw.dim_data.dia IS
'Dia do mes.';

COMMENT ON COLUMN dw.dim_data.mes IS
'Numero do mes.';

COMMENT ON COLUMN dw.dim_data.nome_mes IS
'Nome do mes em portugues.';

COMMENT ON COLUMN dw.dim_data.trimestre IS
'Trimestre do ano.';

COMMENT ON COLUMN dw.dim_data.semestre IS
'Semestre do ano.';

COMMENT ON COLUMN dw.dim_data.ano IS
'Ano de referencia.';

COMMENT ON COLUMN dw.dim_data.dia_semana IS
'Dia da semana correspondente a data.';

COMMENT ON COLUMN dw.dim_data.fim_de_semana IS
'Indica se a data pertence ao fim de semana.';



COMMENT ON TABLE dw.dim_produto IS
'Informacoes descritivas dos produtos comercializados.';

COMMENT ON COLUMN dw.dim_produto.produto_id IS
'Chave primaria do produto no Data Warehouse.';

COMMENT ON COLUMN dw.dim_produto.produto_origem_id IS
'Identificador original do produto no SQL Server.';

COMMENT ON COLUMN dw.dim_produto.nome IS
'Nome comercial do produto.';

COMMENT ON COLUMN dw.dim_produto.codigo IS
'Codigo de identificacao do produto.';

COMMENT ON COLUMN dw.dim_produto.categoria IS
'Categoria comercial do produto.';

COMMENT ON COLUMN dw.dim_produto.subcategoria IS
'Subcategoria comercial do produto.';

COMMENT ON COLUMN dw.dim_produto.cor IS
'Cor do produto.';

COMMENT ON COLUMN dw.dim_produto.tamanho IS
'Tamanho do produto.';

COMMENT ON COLUMN dw.dim_produto.preco_lista IS
'Preco de lista do produto.';

COMMENT ON COLUMN dw.dim_produto.custo_atual IS
'Custo atual do produto registrado na origem.';

COMMENT ON COLUMN dw.dim_produto.atualizado_em IS
'Data e hora da ultima atualizacao no DW.';



COMMENT ON TABLE dw.dim_cliente IS
'Informacoes dos clientes individuais e empresariais.';

COMMENT ON COLUMN dw.dim_cliente.cliente_id IS
'Chave primaria do cliente no Data Warehouse.';

COMMENT ON COLUMN dw.dim_cliente.cliente_origem_id IS
'Identificador original do cliente no SQL Server.';

COMMENT ON COLUMN dw.dim_cliente.nome IS
'Nome do cliente.';

COMMENT ON COLUMN dw.dim_cliente.tipo_cliente IS
'Classificacao do cliente como pessoa ou empresa.';

COMMENT ON COLUMN dw.dim_cliente.empresa IS
'Nome da empresa associada ao cliente.';

COMMENT ON COLUMN dw.dim_cliente.atualizado_em IS
'Data e hora da ultima atualizacao no DW.';



COMMENT ON TABLE dw.dim_territorio IS
'Informacoes geograficas dos territorios de vendas.';

COMMENT ON COLUMN dw.dim_territorio.territorio_id IS
'Chave primaria do territorio no DW.';

COMMENT ON COLUMN dw.dim_territorio.territorio_origem_id IS
'Identificador original do territorio no SQL Server.';

COMMENT ON COLUMN dw.dim_territorio.nome IS
'Nome do territorio comercial.';

COMMENT ON COLUMN dw.dim_territorio.pais_codigo IS
'Codigo do pais associado ao territorio.';

COMMENT ON COLUMN dw.dim_territorio.regiao IS
'Grupo geografico do territorio comercial.';

COMMENT ON COLUMN dw.dim_territorio.atualizado_em IS
'Data e hora da ultima atualizacao no DW.';



COMMENT ON TABLE dw.dim_vendedor IS
'Informacoes dos vendedores da AdventureWorks.';

COMMENT ON COLUMN dw.dim_vendedor.vendedor_id IS
'Chave primaria do vendedor no DW.';

COMMENT ON COLUMN dw.dim_vendedor.vendedor_origem_id IS
'Identificador original do vendedor no SQL Server.';

COMMENT ON COLUMN dw.dim_vendedor.nome IS
'Nome do vendedor.';

COMMENT ON COLUMN dw.dim_vendedor.cargo IS
'Cargo ocupado pelo vendedor.';

COMMENT ON COLUMN dw.dim_vendedor.meta_vendas IS
'Meta comercial cadastrada para o vendedor.';

COMMENT ON COLUMN dw.dim_vendedor.bonus IS
'Valor do bonus associado ao vendedor.';

COMMENT ON COLUMN dw.dim_vendedor.percentual_comissao IS
'Taxa de comissao do vendedor.';

COMMENT ON COLUMN dw.dim_vendedor.atualizado_em IS
'Data e hora da ultima atualizacao no DW.';



COMMENT ON TABLE dw.dim_promocao IS
'Informacoes das ofertas e promocoes comerciais.';

COMMENT ON COLUMN dw.dim_promocao.promocao_id IS
'Chave primaria da promocao no DW.';

COMMENT ON COLUMN dw.dim_promocao.promocao_origem_id IS
'Identificador original da promocao no SQL Server.';

COMMENT ON COLUMN dw.dim_promocao.descricao IS
'Descricao da oferta comercial.';

COMMENT ON COLUMN dw.dim_promocao.tipo IS
'Tipo da promocao comercial.';

COMMENT ON COLUMN dw.dim_promocao.categoria IS
'Categoria da oferta comercial.';

COMMENT ON COLUMN dw.dim_promocao.percentual_desconto IS
'Taxa de desconto associada a promocao.';

COMMENT ON COLUMN dw.dim_promocao.data_inicio IS
'Data inicial de validade da promocao.';

COMMENT ON COLUMN dw.dim_promocao.data_fim IS
'Data final de validade da promocao.';

COMMENT ON COLUMN dw.dim_promocao.quantidade_minima IS
'Quantidade minima exigida para a oferta.';

COMMENT ON COLUMN dw.dim_promocao.quantidade_maxima IS
'Quantidade maxima permitida pela oferta, quando definida.';

COMMENT ON COLUMN dw.dim_promocao.atualizado_em IS
'Data e hora da ultima atualizacao no DW.';



COMMENT ON TABLE dw.dim_envio IS
'Informacoes sobre os metodos de envio dos pedidos.';

COMMENT ON COLUMN dw.dim_envio.envio_id IS
'Chave primaria do metodo de envio no DW.';

COMMENT ON COLUMN dw.dim_envio.envio_origem_id IS
'Identificador original do metodo de envio.';

COMMENT ON COLUMN dw.dim_envio.metodo IS
'Nome do metodo de transporte ou envio.';

COMMENT ON COLUMN dw.dim_envio.custo_base IS
'Custo base do metodo de envio.';

COMMENT ON COLUMN dw.dim_envio.taxa_envio IS
'Taxa cadastrada para o metodo de envio.';

COMMENT ON COLUMN dw.dim_envio.atualizado_em IS
'Data e hora da ultima atualizacao no DW.';



COMMENT ON TABLE dw.dim_canal IS
'Classificacao das vendas por canal comercial.';

COMMENT ON COLUMN dw.dim_canal.canal_id IS
'Chave primaria do canal de vendas.';

COMMENT ON COLUMN dw.dim_canal.venda_online IS
'Indica se a venda foi realizada pelo canal online.';

COMMENT ON COLUMN dw.dim_canal.descricao IS
'Descricao do canal online ou nao online.';



COMMENT ON TABLE dw.fato_vendas IS
'Tabela fato com granularidade de um registro por item do pedido.';

COMMENT ON COLUMN dw.fato_vendas.pedido_origem_id IS
'Identificador original do pedido de venda e parte da chave primaria.';

COMMENT ON COLUMN dw.fato_vendas.item_origem_id IS
'Identificador original do item do pedido e parte da chave primaria.';

COMMENT ON COLUMN dw.fato_vendas.data_pedido_id IS
'Chave estrangeira referente a data do pedido.';

COMMENT ON COLUMN dw.fato_vendas.data_prevista_id IS
'Chave estrangeira referente a data prevista do pedido.';

COMMENT ON COLUMN dw.fato_vendas.data_envio_id IS
'Chave estrangeira referente a data efetiva do envio.';

COMMENT ON COLUMN dw.fato_vendas.produto_id IS
'Chave estrangeira da dimensao produto.';

COMMENT ON COLUMN dw.fato_vendas.cliente_id IS
'Chave estrangeira da dimensao cliente.';

COMMENT ON COLUMN dw.fato_vendas.territorio_id IS
'Chave estrangeira da dimensao territorio.';

COMMENT ON COLUMN dw.fato_vendas.vendedor_id IS
'Chave estrangeira da dimensao vendedor, quando aplicavel.';

COMMENT ON COLUMN dw.fato_vendas.promocao_id IS
'Chave estrangeira da dimensao promocao.';

COMMENT ON COLUMN dw.fato_vendas.envio_id IS
'Chave estrangeira da dimensao envio.';

COMMENT ON COLUMN dw.fato_vendas.canal_id IS
'Chave estrangeira da dimensao canal.';

COMMENT ON COLUMN dw.fato_vendas.quantidade IS
'Quantidade de unidades comercializadas no item.';

COMMENT ON COLUMN dw.fato_vendas.preco_unitario IS
'Preco unitario praticado na venda.';

COMMENT ON COLUMN dw.fato_vendas.percentual_desconto IS
'Taxa de desconto aplicada ao item da venda.';

COMMENT ON COLUMN dw.fato_vendas.receita_bruta IS
'Valor da quantidade multiplicada pelo preco unitario antes do desconto.';

COMMENT ON COLUMN dw.fato_vendas.valor_desconto IS
'Valor monetario do desconto aplicado ao item.';

COMMENT ON COLUMN dw.fato_vendas.receita_liquida IS
'Receita do item apos descontos, sem frete e impostos do pedido.';

COMMENT ON COLUMN dw.fato_vendas.custo_unitario IS
'Custo historico unitario do produto na data da venda. Nulo quando indisponivel.';

COMMENT ON COLUMN dw.fato_vendas.custo_total IS
'Custo historico unitario multiplicado pela quantidade vendida.';

COMMENT ON COLUMN dw.fato_vendas.lucro_bruto IS
'Diferenca entre receita liquida e custo total, quando o custo e conhecido.';

COMMENT ON COLUMN dw.fato_vendas.modificado_origem_em IS
'Data de modificacao na origem utilizada no processamento incremental.';

COMMENT ON COLUMN dw.fato_vendas.carregado_em IS
'Data e hora do carregamento ou atualizacao do registro no DW.';



COMMENT ON TABLE etl.etl_controle IS
'Armazena o controle das execucoes e a marca temporal da carga incremental.';

COMMENT ON COLUMN etl.etl_controle.processo IS
'Identificador do processo ETL.';

COMMENT ON COLUMN etl.etl_controle.ultima_marca_origem IS
'Ultima marca temporal da origem registrada pelo processo.';

COMMENT ON COLUMN etl.etl_controle.ultima_execucao IS
'Data e hora da ultima execucao registrada.';

COMMENT ON COLUMN etl.etl_controle.atualizado_em IS
'Data e hora da atualizacao do controle.';



COMMENT ON TABLE etl.etl_auditoria IS
'Historico de execucoes, resultados e ocorrencias do processo ETL.';

COMMENT ON COLUMN etl.etl_auditoria.auditoria_id IS
'Identificador unico do registro de auditoria.';

COMMENT ON COLUMN etl.etl_auditoria.dag_id IS
'Identificador da DAG no Apache Airflow.';

COMMENT ON COLUMN etl.etl_auditoria.run_id IS
'Identificador da execucao da DAG.';

COMMENT ON COLUMN etl.etl_auditoria.tipo_carga IS
'Classificacao da carga como completa ou incremental.';

COMMENT ON COLUMN etl.etl_auditoria.inicio_execucao IS
'Data e hora de inicio do processamento.';

COMMENT ON COLUMN etl.etl_auditoria.fim_execucao IS
'Data e hora de encerramento do processamento.';

COMMENT ON COLUMN etl.etl_auditoria.status IS
'Situacao da execucao do processo ETL.';

COMMENT ON COLUMN etl.etl_auditoria.marca_anterior IS
'Marca temporal anterior utilizada na extracao incremental.';

COMMENT ON COLUMN etl.etl_auditoria.marca_limite IS
'Limite temporal utilizado na execucao da ETL.';

COMMENT ON COLUMN etl.etl_auditoria.registros_extraidos IS
'Quantidade de registros extraidos da origem.';

COMMENT ON COLUMN etl.etl_auditoria.registros_inseridos IS
'Quantidade de novos registros inseridos no destino.';

COMMENT ON COLUMN etl.etl_auditoria.registros_atualizados IS
'Quantidade de registros atualizados no destino.';

COMMENT ON COLUMN etl.etl_auditoria.registros_ignorados IS
'Quantidade de registros processados sem necessidade de alteracao.';

COMMENT ON COLUMN etl.etl_auditoria.detalhes IS
'Informacoes complementares da execucao em formato JSONB.';

COMMENT ON COLUMN etl.etl_auditoria.mensagem_erro IS
'Mensagem de erro registrada em caso de falha.';

COMMIT;