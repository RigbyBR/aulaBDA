SET client_encoding TO 'UTF8';
-- =====================================================================
-- Arquivo : 04_consultas.sql  (DQL - 12 consultas)
-- ESTADO DE REFERÊNCIA: banco recém-construído com 01 -> 02 -> 03
--   (carga inicial), ANTES de executar o 05_manipulacao.sql.
--   Se o 05 já foi executado, reconstrua: 99 -> 01 -> 02 -> 03 e rode este arquivo.
-- Perguntas do levantamento de requisitos atendidas:
--   P1 -> Q06 | P2 -> Q08 | P3 -> Q09 | P4 -> Q10 | P5 -> Q11 | P6 -> Q12
-- =====================================================================


-- ---------------------------------------------------------------------
-- Q01 - Filtro com IN + AND + comparação
-- Pergunta: Quais vagas ativas são cobertas ou elétricas?
-- ---------------------------------------------------------------------
SELECT id_vaga, codigo, setor, tipo
FROM vaga
WHERE tipo IN ('COBERTA', 'ELETRICA')
  AND ativa = TRUE
ORDER BY codigo;


-- ---------------------------------------------------------------------
-- Q02 - Filtro com ILIKE + OR + IS NULL
-- Pergunta: Quais clientes têm "silva" no nome ou não informaram e-mail
--           (candidatos a atualização cadastral)?
-- ---------------------------------------------------------------------
SELECT id_cliente, nome, email
FROM cliente
WHERE nome ILIKE '%silva%'
   OR email IS NULL
ORDER BY nome;


-- ---------------------------------------------------------------------
-- Q03 - Filtro com BETWEEN + comparação de data + AND
-- Pergunta: Quais estadias a partir de 17/11/2026 tiveram valor entre
--           R$ 20,00 e R$ 50,00?
-- ---------------------------------------------------------------------
SELECT id_estadia, id_veiculo, id_vaga, data_entrada, valor_total
FROM estadia
WHERE valor_total BETWEEN 20.00 AND 50.00
  AND data_entrada >= '2026-11-17 00:00:00'
ORDER BY valor_total DESC, id_estadia;


-- ---------------------------------------------------------------------
-- Q04 - Filtro com LIKE + OR + ILIKE
-- Pergunta: (busca na portaria) Quais veículos têm placa iniciada por "ABC"
--           ou modelo contendo "onix"?
-- ---------------------------------------------------------------------
SELECT id_veiculo, placa, modelo, cor
FROM veiculo
WHERE placa LIKE 'ABC%'
   OR modelo ILIKE '%onix%'
ORDER BY placa;


-- ---------------------------------------------------------------------
-- Q05 - ORDER BY + LIMIT
-- Pergunta: Quais são as 5 estadias encerradas com maior tempo de permanência?
-- (o filtro IS NOT NULL é necessário: no PostgreSQL o NULL vem primeiro em DESC)
-- ---------------------------------------------------------------------
SELECT id_estadia, id_veiculo, id_vaga,
       (data_saida - data_entrada) AS permanencia
FROM estadia
WHERE data_saida IS NOT NULL
ORDER BY (data_saida - data_entrada) DESC
LIMIT 5;


-- ---------------------------------------------------------------------
-- Q06 - INNER JOIN com 4 tabelas   [Pergunta P1 do levantamento]
-- Pergunta: Quais veículos estão estacionados agora, em qual vaga e de quem são?
-- ---------------------------------------------------------------------
SELECT e.id_estadia,
       v.placa,
       v.modelo,
       c.nome       AS cliente,
       vg.codigo    AS vaga,
       e.data_entrada
FROM estadia e
INNER JOIN veiculo v  ON v.id_veiculo  = e.id_veiculo
INNER JOIN cliente c  ON c.id_cliente  = v.id_cliente
INNER JOIN vaga    vg ON vg.id_vaga    = e.id_vaga
WHERE e.data_saida IS NULL
ORDER BY e.data_entrada;


-- ---------------------------------------------------------------------
-- Q07 - INNER JOIN com 2 tabelas (conferência cobrado x pago)
-- Pergunta: Para as estadias com pagamento, o valor pago confere com o valor
--           cobrado? (regra RN10 não garantida por restrição do banco)
-- ---------------------------------------------------------------------
SELECT e.id_estadia,
       e.valor_total,
       p.valor_pago,
       (p.valor_pago - e.valor_total) AS diferenca,
       p.forma_pagamento
FROM estadia e
INNER JOIN pagamento p ON p.id_estadia = e.id_estadia
ORDER BY e.id_estadia;


-- ---------------------------------------------------------------------
-- Q08 - LEFT JOIN com registros sem correspondência   [Pergunta P2]
-- Pergunta: Quais estadias encerradas ainda não têm pagamento registrado?
--           (lista todas as encerradas, e as sem pagamento aparecem como PENDENTE)
-- ---------------------------------------------------------------------
SELECT e.id_estadia,
       v.placa,
       e.data_saida,
       e.valor_total,
       COALESCE(p.forma_pagamento, 'PENDENTE') AS situacao_pagamento
FROM estadia e
INNER JOIN veiculo v ON v.id_veiculo = e.id_veiculo
LEFT JOIN  pagamento p ON p.id_estadia = e.id_estadia
WHERE e.data_saida IS NOT NULL
ORDER BY e.id_estadia;


-- ---------------------------------------------------------------------
-- Q09 - COUNT + SUM + AVG com GROUP BY   [Pergunta P3]
-- Pergunta: Qual a receita arrecadada, a quantidade de pagamentos e o ticket
--           médio por forma de pagamento?
-- ---------------------------------------------------------------------
SELECT forma_pagamento,
       COUNT(*)                  AS qtd_pagamentos,
       SUM(valor_pago)           AS total_arrecadado,
       ROUND(AVG(valor_pago), 2) AS ticket_medio
FROM pagamento
GROUP BY forma_pagamento
ORDER BY total_arrecadado DESC;


-- ---------------------------------------------------------------------
-- Q10 - COUNT + SUM + AVG + MAX com GROUP BY   [Pergunta P4]
-- Pergunta: Qual o número de estadias encerradas, o valor total, a média e o
--           maior valor cobrado por categoria de veículo?
-- ---------------------------------------------------------------------
SELECT c.nome                     AS categoria,
       COUNT(*)                   AS qtd_estadias,
       SUM(e.valor_total)         AS receita_total,
       ROUND(AVG(e.valor_total), 2) AS valor_medio,
       MAX(e.valor_total)         AS maior_valor
FROM estadia e
INNER JOIN veiculo v          ON v.id_veiculo    = e.id_veiculo
INNER JOIN categoria_veiculo c ON c.id_categoria = v.id_categoria
WHERE e.data_saida IS NOT NULL
GROUP BY c.nome
ORDER BY receita_total DESC;


-- ---------------------------------------------------------------------
-- Q11 - GROUP BY + HAVING   [Pergunta P5]
-- Pergunta: Quais vagas foram utilizadas em 2 ou mais estadias (mais reutilizadas)?
-- ---------------------------------------------------------------------
SELECT vg.codigo,
       vg.tipo,
       COUNT(*) AS qtd_estadias
FROM vaga vg
INNER JOIN estadia e ON e.id_vaga = vg.id_vaga
GROUP BY vg.codigo, vg.tipo
HAVING COUNT(*) >= 2
ORDER BY qtd_estadias DESC, vg.codigo;


-- ---------------------------------------------------------------------
-- Q12 - Consulta elaborada: JOIN + GROUP BY + HAVING + SUBCONSULTA   [P6]
-- Pergunta: Quais clientes tiveram consumo total (estadias encerradas) acima
--           da média de consumo por cliente?
-- A subconsulta calcula o consumo de cada cliente e depois a média desses totais.
-- ---------------------------------------------------------------------
SELECT c.id_cliente,
       c.nome,
       SUM(e.valor_total) AS consumo_total
FROM cliente c
INNER JOIN veiculo v ON v.id_cliente = c.id_cliente
INNER JOIN estadia e ON e.id_veiculo = v.id_veiculo
WHERE e.data_saida IS NOT NULL
GROUP BY c.id_cliente, c.nome
HAVING SUM(e.valor_total) > (
        SELECT AVG(t.consumo)
        FROM (
            SELECT SUM(e2.valor_total) AS consumo
            FROM estadia e2
            INNER JOIN veiculo v2 ON v2.id_veiculo = e2.id_veiculo
            WHERE e2.data_saida IS NOT NULL
            GROUP BY v2.id_cliente
        ) AS t
)
ORDER BY consumo_total DESC;
