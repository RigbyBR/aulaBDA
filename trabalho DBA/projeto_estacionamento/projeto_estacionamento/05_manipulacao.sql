SET client_encoding TO 'UTF8';
-- =====================================================================
-- Arquivo : 05_manipulacao.sql  (DML - UPDATE e DELETE com conferência)
-- Execução: após 01, 02, 03 e 04 (carga inicial + consultas).
-- Cada operação é precedida e seguida de um SELECT de conferência.
-- Nenhuma operação é geral: todas têm WHERE.
-- Para repetir: 99 -> 01 -> 02 -> 03 -> 05.
-- =====================================================================


-- #####################################################################
-- UPDATE 1 - alteração INDIVIDUAL (por chave primária)
-- Encerrar a estadia 13 (Hilux na vaga A04): saída 12:30.
-- Cálculo: 4h20 -> 5 horas iniciadas x R$ 10,00 = R$ 50,00 (= teto diário R$ 50,00)
-- #####################################################################
-- Antes:
SELECT id_estadia, id_veiculo, id_vaga, data_entrada, data_saida, valor_total
FROM estadia WHERE id_estadia = 13;

UPDATE estadia
SET data_saida  = '2026-11-25 12:30:00',
    valor_total = 50.00
WHERE id_estadia = 13;

-- Depois:
SELECT id_estadia, id_veiculo, id_vaga, data_entrada, data_saida, valor_total
FROM estadia WHERE id_estadia = 13;


-- #####################################################################
-- UPDATE 2 - alteração de VÁRIOS registros por condição
-- Interditar para reforma as vagas ainda ativas do setor C.
-- #####################################################################
-- Antes (esperado: C01, C02, C04 ativas, C03 já inativa):
SELECT id_vaga, codigo, setor, tipo, ativa
FROM vaga WHERE setor = 'C' ORDER BY id_vaga;

UPDATE vaga
SET ativa = FALSE
WHERE setor = 'C'
  AND ativa = TRUE;

-- Depois (esperado: todas do setor C com ativa = false):
SELECT id_vaga, codigo, setor, tipo, ativa
FROM vaga WHERE setor = 'C' ORDER BY id_vaga;


-- #####################################################################
-- UPDATE 3 - alteração com EXPRESSÃO/CÁLCULO
-- Reajuste de 10% nas tarifas de todas as categorias, exceto MOTO.
-- (As estadias já encerradas não mudam: valor_total guarda o valor da época.)
-- #####################################################################
-- Antes:
SELECT id_categoria, nome, valor_hora, valor_maximo_diario
FROM categoria_veiculo ORDER BY id_categoria;

UPDATE categoria_veiculo
SET valor_hora          = ROUND(valor_hora * 1.10, 2),
    valor_maximo_diario = ROUND(valor_maximo_diario * 1.10, 2)
WHERE nome <> 'MOTO';

-- Depois (esperado: CARRO 8.80/44.00, CAMINHONETE 11.00/55.00, VAN 13.20/66.00, ELETRICO 11.00/55.00):
SELECT id_categoria, nome, valor_hora, valor_maximo_diario
FROM categoria_veiculo ORDER BY id_categoria;


-- #####################################################################
-- DELETE 1 - critério por CHAVE PRIMÁRIA
-- Remover o cliente 8 (Henrique Duarte), cadastro sem nenhum veículo.
-- #####################################################################
-- Antes (esperado: 1 linha, qtd_veiculos = 0):
SELECT c.id_cliente, c.nome,
       (SELECT COUNT(*) FROM veiculo v WHERE v.id_cliente = c.id_cliente) AS qtd_veiculos
FROM cliente c WHERE c.id_cliente = 8;

DELETE FROM cliente
WHERE id_cliente = 8;

-- Depois (esperado: nenhuma linha):
SELECT id_cliente, nome FROM cliente WHERE id_cliente = 8;


-- #####################################################################
-- DELETE 2 - critério por CONDIÇÃO + subconsulta (protege o histórico)
-- Remover vagas inativas que NUNCA tiveram estadia.
-- Vagas inativas com histórico (C01 e C02) são preservadas.
-- #####################################################################
-- Antes (esperado: C01, C02, C03, C04 inativas, apenas C03 e C04 sem estadias):
SELECT vg.id_vaga, vg.codigo, vg.ativa,
       (SELECT COUNT(*) FROM estadia e WHERE e.id_vaga = vg.id_vaga) AS qtd_estadias
FROM vaga vg WHERE vg.ativa = FALSE ORDER BY vg.id_vaga;

DELETE FROM vaga
WHERE ativa = FALSE
  AND NOT EXISTS (SELECT 1 FROM estadia e WHERE e.id_vaga = vaga.id_vaga);

-- Depois (esperado: restam C01 e C02):
SELECT vg.id_vaga, vg.codigo, vg.ativa,
       (SELECT COUNT(*) FROM estadia e WHERE e.id_vaga = vg.id_vaga) AS qtd_estadias
FROM vaga vg WHERE vg.ativa = FALSE ORDER BY vg.id_vaga;


-- #####################################################################
-- DELETE 3 - TRATAMENTO DE DEPENDÊNCIAS entre tabelas
-- Remover o veículo 8 (Volkswagen Polo) e todo o seu histórico, como em um
-- pedido de exclusão de dados. Como as chaves estrangeiras são RESTRICT, a
-- exclusão precisa seguir a ordem dos filhos para o pai:
--   pagamento -> estadia -> veiculo
-- (apagar o veículo primeiro seria rejeitado, ver teste T10).
-- Tudo em uma transação: ou apaga tudo, ou nada.
-- #####################################################################
-- Antes (esperado: 1 linha - veículo 8, estadia 9, pagamento 9):
SELECT v.id_veiculo, v.placa, e.id_estadia, p.id_pagamento
FROM veiculo v
LEFT JOIN estadia   e ON e.id_veiculo = v.id_veiculo
LEFT JOIN pagamento p ON p.id_estadia = e.id_estadia
WHERE v.id_veiculo = 8;

BEGIN;
    DELETE FROM pagamento
    WHERE id_estadia IN (SELECT id_estadia FROM estadia WHERE id_veiculo = 8);

    DELETE FROM estadia
    WHERE id_veiculo = 8;

    DELETE FROM veiculo
    WHERE id_veiculo = 8;
COMMIT;

-- Depois (esperado: nenhuma linha):
SELECT v.id_veiculo, v.placa, e.id_estadia, p.id_pagamento
FROM veiculo v
LEFT JOIN estadia   e ON e.id_veiculo = v.id_veiculo
LEFT JOIN pagamento p ON p.id_estadia = e.id_estadia
WHERE v.id_veiculo = 8;

-- Contagem final (esperado: categoria 5, cliente 7, vaga 9, veiculo 9, estadia 13, pagamento 9)
SELECT 'categoria_veiculo' AS tabela, COUNT(*) AS registros FROM categoria_veiculo
UNION ALL SELECT 'cliente',   COUNT(*) FROM cliente
UNION ALL SELECT 'vaga',      COUNT(*) FROM vaga
UNION ALL SELECT 'veiculo',   COUNT(*) FROM veiculo
UNION ALL SELECT 'estadia',   COUNT(*) FROM estadia
UNION ALL SELECT 'pagamento', COUNT(*) FROM pagamento;
