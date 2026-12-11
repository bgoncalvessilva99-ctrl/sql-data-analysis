-- =====================================================
-- PROJETO: ANP Call Center
-- AUTOR DO PROJETO: Bruno Gonçalves da Silva
-- BANCO DE DADOS: PostgreSQL 18
-- PROJETO ORIGINAL: Junho de 2026
--
-- Consultas reconstruídas com auxílio de IA
-- para documentação do portfólio profissional.
-- Base de dados fictícia.
-- =====================================================


-- =====================================================
-- 01. TOTAL DE ATENDIMENTOS
-- =====================================================

SELECT
    SUM(total_casos) AS total_atendimentos
FROM fatoCasos;


-- =====================================================
-- 02. TOTAL DE CASOS ABERTOS E FECHADOS
-- =====================================================

SELECT
    SUM(total_fechados) AS casos_fechados,
    SUM(total_abertos) AS casos_abertos
FROM fatoCasos;


-- =====================================================
-- 03. TAXA DE RESOLUÇÃO
-- =====================================================

-- Considera apenas respostas válidas (YES e NO).

SELECT
    SUM(total_yes) AS resolucoes_positivas,
    SUM(total_no) AS resolucoes_negativas,

    ROUND(
        100.0 * SUM(total_yes) /
        NULLIF(SUM(total_yes + total_no), 0),
        2
    ) AS percentual_resolucao

FROM fatoCasos;


-- =====================================================
-- 04. TAXA DE FECHAMENTO
-- =====================================================

SELECT
    ROUND(
        100.0 * SUM(total_fechados) /
        NULLIF(SUM(total_casos), 0),
        2
    ) AS percentual_fechamento

FROM fatoCasos;


-- =====================================================
-- 05. TEMPO MÉDIO DE ATUALIZAÇÃO
-- =====================================================

-- Média ponderada pela quantidade de registros válidos.

SELECT
    ROUND(
        SUM(
            tempo_medio_atualizacao_horas *
            qtd_atualizacoes_validas
        ) /
        NULLIF(SUM(qtd_atualizacoes_validas), 0),
        2
    ) AS tempo_medio_atualizacao_horas

FROM fatoCasos;


-- =====================================================
-- 06. TEMPO MÉDIO DE FECHAMENTO
-- =====================================================

SELECT
    ROUND(
        SUM(
            tempo_medio_fechamento_horas *
            qtd_fechamentos_validos
        ) /
        NULLIF(SUM(qtd_fechamentos_validos), 0),
        2
    ) AS tempo_medio_fechamento_horas

FROM fatoCasos;


-- =====================================================
-- 07. ATENDIMENTOS POR CANAL DE ENTRADA
-- =====================================================

SELECT
    dc.canal_entrada,
    SUM(f.total_casos) AS total_atendimentos

FROM fatoCasos f

JOIN dimCanal dc
    ON dc.id_canal = f.id_canal

GROUP BY dc.canal_entrada

ORDER BY total_atendimentos DESC;


-- =====================================================
-- 08. ATENDIMENTOS POR PAÍS
-- =====================================================

SELECT
    dp.pais,
    SUM(f.total_casos) AS total_atendimentos

FROM fatoCasos f

JOIN dimPais dp
    ON dp.id_pais = f.id_pais

GROUP BY dp.pais

ORDER BY total_atendimentos DESC;


-- =====================================================
-- 09. DISTRIBUIÇÃO DOS CASOS POR STATUS
-- =====================================================

SELECT
    ds.status,
    SUM(f.total_casos) AS total_casos

FROM fatoCasos f

JOIN dimStatus ds
    ON ds.id_status = f.id_status

GROUP BY ds.status

ORDER BY total_casos DESC;


-- =====================================================
-- 10. DESEMPENHO POR FUNCIONÁRIO
-- =====================================================

SELECT
    df.nomeagen AS funcionario,

    SUM(f.total_casos) AS total_atendimentos,

    SUM(f.total_fechados) AS casos_fechados,

    SUM(f.total_abertos) AS casos_abertos,

    ROUND(
        100.0 * SUM(f.total_fechados) /
        NULLIF(SUM(f.total_casos), 0),
        2
    ) AS percentual_fechamento,

    ROUND(
        100.0 * SUM(f.total_yes) /
        NULLIF(SUM(f.total_yes + f.total_no), 0),
        2
    ) AS percentual_resolucao

FROM fatoCasos f

JOIN dimFuncionario df
    ON df.id_funcionario = f.id_funcionario

GROUP BY df.nomeagen

ORDER BY total_atendimentos DESC;


-- =====================================================
-- 11. DESEMPENHO POR SUPERVISOR
-- =====================================================

SELECT
    ds.nomesupe AS supervisor,

    SUM(f.total_casos) AS total_atendimentos,

    SUM(f.total_fechados) AS casos_fechados,

    SUM(f.total_abertos) AS casos_abertos,

    ROUND(
        100.0 * SUM(f.total_fechados) /
        NULLIF(SUM(f.total_casos), 0),
        2
    ) AS percentual_fechamento

FROM fatoCasos f

JOIN dimSupervisor ds
    ON ds.id_supervisor = f.id_supervisor

GROUP BY ds.nomesupe

ORDER BY total_atendimentos DESC;


-- =====================================================
-- 12. EVOLUÇÃO MENSAL DOS ATENDIMENTOS
-- =====================================================

SELECT
    dc.ano,
    dc.mes,

    SUM(f.total_casos) AS total_atendimentos,

    SUM(f.total_fechados) AS casos_fechados,

    SUM(f.total_abertos) AS casos_abertos

FROM fatoCasos f

JOIN dimCalendario dc
    ON dc.id_data = f.id_data

GROUP BY dc.ano, dc.mes

ORDER BY dc.ano, dc.mes;


-- =====================================================
-- 13. PRINCIPAIS MOTIVOS DE ATENDIMENTO
-- =====================================================

SELECT
    dm.motivo_chamador,

    SUM(f.total_casos) AS total_atendimentos

FROM fatoCasos f

JOIN dimMotivo dm
    ON dm.id_motivo = f.id_motivo

GROUP BY dm.motivo_chamador

ORDER BY total_atendimentos DESC

LIMIT 10;


-- =====================================================
-- 14. VALIDAÇÃO DA QUALIDADE DOS DADOS
-- =====================================================

SELECT
    COUNT(*) AS total_registros,

    COUNT(DISTINCT id_caso) AS ids_distintos,

    COUNT(*) FILTER (
        WHERE id_caso IS NULL
            OR TRIM(id_caso) = ''
    ) AS ids_ausentes

FROM histCasosTrabalhados;


-- Identificação de identificadores repetidos.
-- Repetições não representam necessariamente
-- duplicidades indevidas.

SELECT
    id_caso,
    COUNT(*) AS quantidade_registros

FROM histCasosTrabalhados

WHERE id_caso IS NOT NULL
    AND TRIM(id_caso) <> ''

GROUP BY id_caso

HAVING COUNT(*) > 1

ORDER BY quantidade_registros DESC;


-- =====================================================
-- 15. VALIDAÇÃO ENTRE ORIGEM E TABELA FATO
-- =====================================================

SELECT
    (
        SELECT COUNT(*)
        FROM histCasosTrabalhados
    ) AS registros_origem,

    (
        SELECT SUM(total_casos)
        FROM fatoCasos
    ) AS registros_consolidados,

    (
        SELECT COUNT(*)
        FROM histCasosTrabalhados
    ) -
    (
        SELECT COALESCE(SUM(total_casos), 0)
        FROM fatoCasos
    ) AS diferenca;


-- =====================================================
-- FIM DO SCRIPT
-- SQL | Business Intelligence | Performance Analytics
-- =====================================================
