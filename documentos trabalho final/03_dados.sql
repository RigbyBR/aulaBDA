SET client_encoding TO 'UTF8';
-- =====================================================================
-- Arquivo : 03_dados.sql  (DML - carga inicial com dados FICTÍCIOS)
-- Execução: após 01 e 02, com as tabelas VAZIAS (banco recém-criado/reconstruído).
-- Obs.    : os ids são gerados automaticamente (IDENTITY) na ordem dos INSERTs
--           (1, 2, 3...). As chaves estrangeiras abaixo dependem dessa ordem
--           por isso não rode este script duas vezes sem antes reconstruir o banco.
-- Todos os nomes, CPFs, telefones, e-mails e placas são inventados.
-- =====================================================================

-- ---------------------------------------------------------------------
-- categoria_veiculo (5 registros) - ids 1..5
-- ---------------------------------------------------------------------
INSERT INTO categoria_veiculo (nome, valor_hora, valor_maximo_diario) VALUES
('MOTO',         4.00, 20.00),   -- id 1
('CARRO',        8.00, 40.00),   -- id 2
('CAMINHONETE', 10.00, 50.00),   -- id 3
('VAN',         12.00, 60.00),   -- id 4
('ELETRICO',    10.00, 50.00);   -- id 5

-- ---------------------------------------------------------------------
-- cliente (8 registros) - ids 1..8
-- Inclui clientes sem e-mail/telefone e clientes SEM veículo (7 e 8).
-- ---------------------------------------------------------------------
INSERT INTO cliente (nome, cpf, telefone, email, data_cadastro) VALUES
('Ana Paula Souza',      '11111111101', '(18) 90000-0001', 'ana.souza@exemplo.com',        '2026-01-10'),  -- id 1
('Bruno Lima da Silva',  '11111111102', '(18) 90000-0002', 'bruno.lima@exemplo.com',       '2026-02-03'),  -- id 2
('Carla Mendes',         '11111111103', '(18) 90000-0003', 'carla.mendes@exemplo.com',     '2026-03-15'),  -- id 3
('Diego Ferreira Silva', '11111111104', '(18) 90000-0004', NULL,                           '2026-04-20'),  -- id 4
('Elisa Rocha',          '11111111105', NULL,              'elisa.rocha@exemplo.com',      '2026-05-08'),  -- id 5
('Felipe Andrade',       '11111111106', '(18) 90000-0006', 'felipe.andrade@exemplo.com',   '2026-06-12'),  -- id 6
('Gabriela Nunes',       '11111111107', '(18) 90000-0007', NULL,                           '2026-09-01'),  -- id 7 (sem veículo)
('Henrique Duarte',      '11111111108', '(18) 90000-0008', 'henrique.duarte@exemplo.com',  '2026-10-05');  -- id 8 (sem veículo)

-- ---------------------------------------------------------------------
-- vaga (11 registros) - ids 1..11
-- B02, C03 e C04 nunca serão usadas (permitem ver vagas sem estadias).
-- C03 já começa inativa (em obras).
-- ---------------------------------------------------------------------
INSERT INTO vaga (codigo, setor, tipo, ativa) VALUES
('A01', 'A', 'COMUM',        TRUE),    -- id 1
('A02', 'A', 'COMUM',        TRUE),    -- id 2
('A03', 'A', 'PREFERENCIAL', TRUE),    -- id 3
('A04', 'A', 'COBERTA',      TRUE),    -- id 4
('B01', 'B', 'COMUM',        TRUE),    -- id 5
('B02', 'B', 'COMUM',        TRUE),    -- id 6
('B03', 'B', 'ELETRICA',     TRUE),    -- id 7
('C01', 'C', 'MOTO',         TRUE),    -- id 8
('C02', 'C', 'MOTO',         TRUE),    -- id 9
('C03', 'C', 'COMUM',        FALSE),   -- id 10
('C04', 'C', 'COBERTA',      TRUE);    -- id 11

-- ---------------------------------------------------------------------
-- veiculo (10 registros) - ids 1..10
-- (placa, modelo, cor, id_cliente, id_categoria)
-- O veículo 10 nunca foi estacionado.
-- ---------------------------------------------------------------------
INSERT INTO veiculo (placa, modelo, cor, id_cliente, id_categoria) VALUES
('ABC1D23', 'Fiat Argo',          'Branco',   1, 2),   -- id 1
('BRA2E19', 'Honda CG 160',       'Preta',    2, 1),   -- id 2
('CAR3F45', 'Toyota Hilux',       'Prata',    3, 3),   -- id 3
('DEF4G56', 'Renault Master',     'Branca',   4, 4),   -- id 4
('EFG5H67', 'BYD Dolphin',        'Azul',     5, 5),   -- id 5
('FGH6I78', 'Chevrolet Onix',     'Vermelho', 1, 2),   -- id 6
('GHI7J89', 'Yamaha Fazer 250',   'Azul',     6, 1),   -- id 7
('HIJ8K90', 'Volkswagen Polo',    'Cinza',    2, 2),   -- id 8
('IJK9L01', 'Hyundai HB20',       'Prata',    3, 2),   -- id 9
('JKL0M12', 'Fiat Strada',        'Branca',   6, 3);   -- id 10

-- ---------------------------------------------------------------------
-- estadia (14 registros) - ids 1..14   (tabela de movimentação)
-- (id_veiculo, id_vaga, data_entrada, data_saida, valor_total)
-- Regra de cobrança usada para calcular valor_total:
--   horas iniciadas x valor_hora da categoria, limitado ao valor_maximo_diario.
-- As estadias 13 e 14 estão EM ANDAMENTO (saída e valor nulos).
-- ---------------------------------------------------------------------
INSERT INTO estadia (id_veiculo, id_vaga, data_entrada, data_saida, valor_total) VALUES
(1, 1, '2026-11-16 08:00', '2026-11-16 10:30', 24.00),   -- id 1  : 2h30 -> 3h x 8   = 24
(2, 8, '2026-11-16 09:15', '2026-11-16 11:00',  8.00),   -- id 2  : 1h45 -> 2h x 4   = 8
(3, 4, '2026-11-17 13:00', '2026-11-17 18:20', 50.00),   -- id 3  : 5h20 -> 6h x 10  = 60 -> teto 50
(5, 7, '2026-11-17 14:00', '2026-11-17 16:00', 20.00),   -- id 4  : 2h   -> 2h x 10  = 20
(4, 5, '2026-11-18 07:30', '2026-11-18 12:10', 60.00),   -- id 5  : 4h40 -> 5h x 12  = 60
(6, 2, '2026-11-18 18:00', '2026-11-18 19:00',  8.00),   -- id 6  : 1h   -> 1h x 8   = 8
(7, 9, '2026-11-19 08:30', '2026-11-19 17:45', 20.00),   -- id 7  : 9h15 -> 10h x 4  = 40 -> teto 20
(1, 1, '2026-11-20 09:00', '2026-11-20 12:00', 24.00),   -- id 8  : 3h   -> 3h x 8   = 24
(8, 2, '2026-11-20 14:00', '2026-11-20 15:30', 16.00),   -- id 9  : 1h30 -> 2h x 8   = 16
(9, 5, '2026-11-21 10:00', '2026-11-21 14:05', 40.00),   -- id 10 : 4h05 -> 5h x 8   = 40
(2, 8, '2026-11-23 08:00', '2026-11-23 08:50',  4.00),   -- id 11 : 50min-> 1h x 4   = 4
(6, 1, '2026-11-24 16:00', '2026-11-24 19:40', 32.00),   -- id 12 : 3h40 -> 4h x 8   = 32
(3, 4, '2026-11-25 08:10', NULL,                NULL),   -- id 13 : em andamento
(5, 7, '2026-11-25 09:00', NULL,                NULL);   -- id 14 : em andamento

-- ---------------------------------------------------------------------
-- pagamento (10 registros)
-- Estadias 11 e 12 estão encerradas mas SEM pagamento (pendências)
-- estadias 13 e 14 ainda estão em andamento.
-- (id_estadia, forma_pagamento, valor_pago, data_pagamento)
-- ---------------------------------------------------------------------
INSERT INTO pagamento (id_estadia, forma_pagamento, valor_pago, data_pagamento) VALUES
(1,  'PIX',            24.00, '2026-11-16 10:32'),
(2,  'DINHEIRO',        8.00, '2026-11-16 11:02'),
(3,  'CARTAO_CREDITO', 50.00, '2026-11-17 18:22'),
(4,  'CARTAO_DEBITO',  20.00, '2026-11-17 16:03'),
(5,  'PIX',            60.00, '2026-11-18 12:12'),
(6,  'DINHEIRO',        8.00, '2026-11-18 19:02'),
(7,  'PIX',            20.00, '2026-11-19 17:47'),
(8,  'CARTAO_DEBITO',  24.00, '2026-11-20 12:01'),
(9,  'PIX',            16.00, '2026-11-20 15:33'),
(10, 'CARTAO_CREDITO', 40.00, '2026-11-21 14:06');

-- Conferência rápida da carga (esperado: 5, 8, 11, 10, 14, 10)
SELECT 'categoria_veiculo' AS tabela, COUNT(*) AS registros FROM categoria_veiculo
UNION ALL SELECT 'cliente',   COUNT(*) FROM cliente
UNION ALL SELECT 'vaga',      COUNT(*) FROM vaga
UNION ALL SELECT 'veiculo',   COUNT(*) FROM veiculo
UNION ALL SELECT 'estadia',   COUNT(*) FROM estadia
UNION ALL SELECT 'pagamento', COUNT(*) FROM pagamento;
