SET client_encoding TO 'UTF8';
-- =====================================================================
-- Arquivo : 99_limpeza.sql
-- *** ATENÇÃO: SCRIPT DESTRUTIVO ***
-- Apaga TODAS as tabelas do projeto e TODOS os dados.
-- Uso opcional e restrito ao AMBIENTE DE TESTES. Não faz parte da execução normal.
-- Ordem: das tabelas "filhas" para as "pais" (respeita as chaves estrangeiras).
-- Para reconstruir o banco depois: 01 -> 02 -> 03.
-- =====================================================================
DROP TABLE IF EXISTS pagamento;
DROP TABLE IF EXISTS estadia;
DROP TABLE IF EXISTS veiculo;
DROP TABLE IF EXISTS vaga;
DROP TABLE IF EXISTS categoria_veiculo;
DROP TABLE IF EXISTS cliente;
