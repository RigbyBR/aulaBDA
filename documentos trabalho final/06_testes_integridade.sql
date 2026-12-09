SET client_encoding TO 'UTF8';
-- =====================================================================
-- Arquivo : 06_testes_integridade.sql
-- *** TESTES INTENCIONALMENTE INVÁLIDOS - TODOS DEVEM GERAR ERRO ***
-- Execução: DEPOIS do 05, um teste por vez (selecione e execute cada comando).
-- Não faz parte da execução normal. Como cada comando é rejeitado, o estado
-- do banco não muda (apenas a sequência do IDENTITY pode avançar - sem problema).
-- Os testes valem tanto na carga inicial quanto após o 05 (usam registros
-- que não são removidos pelo 05).
-- Registre no relatório: comando, regra testada, resultado esperado e o erro
-- que o SEU PostgreSQL mostrou.
-- =====================================================================


-- T01 - Violação de CHAVE PRIMÁRIA (id já existente)
-- Esperado: ERROR duplicate key value violates unique constraint "pk_cliente"
INSERT INTO cliente (id_cliente, nome, cpf)
VALUES (1, 'Teste Chave Duplicada', '99999999901');


-- T02 - Violação de UNIQUE (placa já cadastrada)
-- Esperado: ERROR duplicate key value violates unique constraint "uq_veiculo_placa"
INSERT INTO veiculo (placa, modelo, cor, id_cliente, id_categoria)
VALUES ('ABC1D23', 'Modelo Teste', 'Preto', 1, 2);


-- T03 - Violação de CHAVE ESTRANGEIRA (cliente inexistente)
-- Esperado: ERROR insert or update on table "veiculo" violates foreign key constraint "fk_veiculo_cliente"
INSERT INTO veiculo (placa, modelo, cor, id_cliente, id_categoria)
VALUES ('KLM1N23', 'Modelo Teste', 'Preto', 999, 2);


-- T04 - Violação de NOT NULL (nome obrigatório)
-- Esperado: ERROR null value in column "nome" of relation "cliente" violates not-null constraint
INSERT INTO cliente (nome, cpf)
VALUES (NULL, '99999999902');


-- T05 - Violação de CHECK (tarifa por hora deve ser maior que zero)
-- Esperado: ERROR new row for relation "categoria_veiculo" violates check constraint "ck_categoria_valor_hora"
INSERT INTO categoria_veiculo (nome, valor_hora, valor_maximo_diario)
VALUES ('TESTE', -5.00, 20.00);


-- T06 - Violação de CHECK (saída anterior à entrada)
-- Esperado: ERROR new row for relation "estadia" violates check constraint "ck_estadia_periodo"
INSERT INTO estadia (id_veiculo, id_vaga, data_entrada, data_saida, valor_total)
VALUES (1, 6, '2026-11-25 10:00:00', '2026-11-25 09:00:00', 8.00);


-- T07 - Violação de CHECK criado via ALTER TABLE (e-mail inválido)
-- Esperado: ERROR new row for relation "cliente" violates check constraint "ck_cliente_email"
INSERT INTO cliente (nome, cpf, email)
VALUES ('Teste E-mail', '99999999903', 'email-invalido');


-- T08 - Vaga já ocupada (índice único parcial: 1 estadia em andamento por vaga)
-- A estadia 14 (veículo 5) está em andamento na vaga 7 (B03).
-- Esperado: ERROR duplicate key value violates unique constraint "uq_estadia_vaga_aberta"
INSERT INTO estadia (id_veiculo, id_vaga, data_entrada)
VALUES (1, 7, '2026-11-25 13:00:00');


-- T09 - Veículo já estacionado (índice único parcial: 1 estadia em andamento por veículo)
-- O veículo 5 já tem a estadia 14 em andamento, a vaga 6 (B02) está livre.
-- Esperado: ERROR duplicate key value violates unique constraint "uq_estadia_veiculo_aberto"
INSERT INTO estadia (id_veiculo, id_vaga, data_entrada)
VALUES (5, 6, '2026-11-25 13:00:00');


-- T10 - Exclusão de registro referenciado (ON DELETE RESTRICT)
-- O veículo 1 possui estadias, não pode ser excluído antes delas.
-- Esperado: ERROR update or delete on table "veiculo" violates foreign key constraint "fk_estadia_veiculo" on table "estadia"
DELETE FROM veiculo
WHERE id_veiculo = 1;
