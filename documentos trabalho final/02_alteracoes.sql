SET client_encoding TO 'UTF8';
-- =====================================================================
-- Arquivo : 02_alteracoes.sql  (DDL - evolução da estrutura)
-- Execução: UMA ÚNICA VEZ, logo após o 01_estrutura.sql e ANTES do 03.
--           Executar de novo causa erro (coluna/restrição já existente).
--           Para recomeçar: 99_limpeza.sql -> 01 -> 02 -> 03.
-- A versão final do modelo (relatório e diagramas) já inclui estas alterações.
-- =====================================================================

-- ALTER 1 - adicionar coluna: data de cadastro do cliente (auditoria/relatórios)
ALTER TABLE cliente
    ADD COLUMN data_cadastro DATE NOT NULL DEFAULT CURRENT_DATE;

-- ALTER 2 - ajustar tipo/tamanho: modelos com nomes longos (VARCHAR 50 -> 60)
ALTER TABLE veiculo
    ALTER COLUMN modelo TYPE VARCHAR(60);

-- ALTER 3 - adicionar restrição: e-mail, quando informado, deve ter formato básico válido
ALTER TABLE cliente
    ADD CONSTRAINT ck_cliente_email CHECK (email LIKE '%@%.%');
