-- =====================================================
-- PROJETO: ANP Call Center
-- AUTOR DO PROJETO: Bruno Gonçalves da Silva
-- BANCO DE DADOS: PostgreSQL 18
-- PROJETO ORIGINAL: Junho de 2026
--
-- Script reconstruído com auxílio de IA para o portfólio,
-- utilizando a estrutura do relatório e do CSV original.
-- =====================================================


CREATE OR REPLACE PROCEDURE atualizar_modelo_anp()

LANGUAGE plpgsql

AS $$

BEGIN

    -- =================================================
    -- 01. TRATAMENTO E PADRONIZAÇÃO DOS DADOS
    -- =================================================

    DROP TABLE IF EXISTS pg_temp.tmp_casos;

    CREATE TEMP TABLE tmp_casos
    ON COMMIT DROP AS

    SELECT
        id_caso,

        COALESCE(
            NULLIF(TRIM(pais), ''),
            'Não informado'
        ) AS pais,

        COALESCE(
            NULLIF(TRIM(canal_entrada), ''),
            'Não informado'
        ) AS canal_entrada,

        COALESCE(
            NULLIF(TRIM(status), ''),
            'Não informado'
        ) AS status,

        UPPER(TRIM(resolucao)) AS resolucao,

        COALESCE(
            NULLIF(TRIM(motivo_chamador), ''),
            'Não informado'
        ) AS motivo_chamador,

        COALESCE(
            NULLIF(TRIM(nomeagen), ''),
            'Não informado'
        ) AS nomeagen,

        COALESCE(
            NULLIF(TRIM(nomesupe), ''),
            'Não informado'
        ) AS nomesupe,

        CASE
            WHEN NULLIF(TRIM(data_hora_criacao), '') IS NOT NULL
                AND data_hora_criacao NOT LIKE '01/01/1900%'
            THEN TO_TIMESTAMP(
                data_hora_criacao,
                'DD/MM/YYYY HH24:MI'
            )::TIMESTAMP
        END AS data_criacao,

        CASE
            WHEN NULLIF(TRIM(data_hora_atualizacao), '') IS NOT NULL
                AND data_hora_atualizacao NOT LIKE '01/01/1900%'
            THEN TO_TIMESTAMP(
                data_hora_atualizacao,
                'DD/MM/YYYY HH24:MI'
            )::TIMESTAMP
        END AS data_atualizacao,

        CASE
            WHEN NULLIF(TRIM(data_hora_fechamento), '') IS NOT NULL
                AND data_hora_fechamento NOT LIKE '01/01/1900%'
            THEN TO_TIMESTAMP(
                data_hora_fechamento,
                'DD/MM/YYYY HH24:MI'
            )::TIMESTAMP
        END AS data_fechamento

    FROM histCasosTrabalhados;


    -- Evita atualizar o modelo com uma base vazia
    -- ou com registros sem data de criação.

    IF NOT EXISTS (SELECT 1 FROM tmp_casos) THEN
        RAISE EXCEPTION 'A tabela de origem está vazia.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM tmp_casos
        WHERE data_criacao IS NULL
    ) THEN
        RAISE EXCEPTION 'Existem registros sem data de criação.';
    END IF;


    -- =================================================
    -- 02. DIMENSÃO FUNCIONÁRIO
    -- =================================================

    INSERT INTO dimFuncionario (nomeagen)

    SELECT DISTINCT nomeagen
    FROM tmp_casos

    ON CONFLICT (nomeagen) DO NOTHING;


    -- =================================================
    -- 03. DIMENSÃO SUPERVISOR
    -- =================================================

    INSERT INTO dimSupervisor (nomesupe)

    SELECT DISTINCT nomesupe
    FROM tmp_casos

    ON CONFLICT (nomesupe) DO NOTHING;


    -- =================================================
    -- 04. DIMENSÃO CALENDÁRIO
    -- =================================================

    INSERT INTO dimCalendario (
        data,
        dia,
        mes,
        ano,
        mes_ano
    )

    SELECT DISTINCT
        data_criacao::DATE,
        EXTRACT(DAY FROM data_criacao)::INTEGER,
        EXTRACT(MONTH FROM data_criacao)::INTEGER,
        EXTRACT(YEAR FROM data_criacao)::INTEGER,
        TO_CHAR(data_criacao, 'MM/YYYY')

    FROM tmp_casos

    ON CONFLICT (data) DO NOTHING;


    -- =================================================
    -- 05. DIMENSÃO MOTIVO
    -- =================================================

    INSERT INTO dimMotivo (motivo_chamador)

    SELECT DISTINCT motivo_chamador
    FROM tmp_casos

    ON CONFLICT (motivo_chamador) DO NOTHING;


    -- =================================================
    -- 06. DIMENSÃO STATUS
    -- =================================================

    INSERT INTO dimStatus (status)

    SELECT DISTINCT status
    FROM tmp_casos

    ON CONFLICT (status) DO NOTHING;


    -- =================================================
    -- 07. DIMENSÃO CANAL
    -- =================================================

    INSERT INTO dimCanal (canal_entrada)

    SELECT DISTINCT canal_entrada
    FROM tmp_casos

    ON CONFLICT (canal_entrada) DO NOTHING;


    -- =================================================
    -- 08. DIMENSÃO PAÍS
    -- =================================================

    INSERT INTO dimPais (pais)

    SELECT DISTINCT pais
    FROM tmp_casos

    ON CONFLICT (pais) DO NOTHING;


    -- =================================================
    -- 09. ATUALIZAÇÃO DA TABELA FATO
    -- =================================================

    -- Remove os indicadores anteriores para evitar
    -- duplicidade durante uma nova atualização.

    TRUNCATE TABLE fatoCasos;


    INSERT INTO fatoCasos (

        id_data,
        id_funcionario,
        id_supervisor,
        id_motivo,
        id_status,
        id_canal,
        id_pais,

        total_casos,
        total_fechados,
        total_abertos,
        total_yes,
        total_no,

        tempo_medio_atualizacao_horas,
        tempo_medio_fechamento_horas,

        qtd_atualizacoes_validas,
        qtd_fechamentos_validos

    )

    SELECT

        dc.id_data,
        df.id_funcionario,
        ds.id_supervisor,
        dm.id_motivo,
        dst.id_status,
        dca.id_canal,
        dp.id_pais,


        -- Total de registros de atendimento.

        COUNT(*) AS total_casos,


        -- Casos fechados.

        COUNT(*) FILTER (
            WHERE UPPER(t.status) = 'DONE'
        ) AS total_fechados,


        -- Casos abertos.

        COUNT(*) FILTER (
            WHERE UPPER(t.status) <> 'DONE'
        ) AS total_abertos,


        -- Atendimentos com resolução positiva.

        COUNT(*) FILTER (
            WHERE t.resolucao = 'YES'
        ) AS total_yes,


        -- Atendimentos com resolução negativa.

        COUNT(*) FILTER (
            WHERE t.resolucao = 'NO'
        ) AS total_no,


        -- Tempo médio de atualização em horas.

        AVG(
            EXTRACT(
                EPOCH FROM (
                    t.data_atualizacao - t.data_criacao
                )
            ) / 3600.0
        ) FILTER (
            WHERE t.data_atualizacao >= t.data_criacao
        ) AS tempo_medio_atualizacao_horas,


        -- Tempo médio de fechamento em horas.

        AVG(
            EXTRACT(
                EPOCH FROM (
                    t.data_fechamento - t.data_criacao
                )
            ) / 3600.0
        ) FILTER (
            WHERE t.data_fechamento >= t.data_criacao
                AND UPPER(t.status) = 'DONE'
        ) AS tempo_medio_fechamento_horas,


        -- Contadores auxiliares para médias ponderadas.

        COUNT(*) FILTER (
            WHERE t.data_atualizacao >= t.data_criacao
        ) AS qtd_atualizacoes_validas,

        COUNT(*) FILTER (
            WHERE t.data_fechamento >= t.data_criacao
                AND UPPER(t.status) = 'DONE'
        ) AS qtd_fechamentos_validos


    FROM tmp_casos t

    JOIN dimCalendario dc
        ON dc.data = t.data_criacao::DATE

    JOIN dimFuncionario df
        ON df.nomeagen = t.nomeagen

    JOIN dimSupervisor ds
        ON ds.nomesupe = t.nomesupe

    JOIN dimMotivo dm
        ON dm.motivo_chamador = t.motivo_chamador

    JOIN dimStatus dst
        ON dst.status = t.status

    JOIN dimCanal dca
        ON dca.canal_entrada = t.canal_entrada

    JOIN dimPais dp
        ON dp.pais = t.pais


    GROUP BY

        dc.id_data,
        df.id_funcionario,
        ds.id_supervisor,
        dm.id_motivo,
        dst.id_status,
        dca.id_canal,
        dp.id_pais;


    -- =================================================
    -- 10. VALIDAÇÃO DA ATUALIZAÇÃO
    -- =================================================

    IF (
        SELECT COALESCE(SUM(total_casos), 0)
        FROM fatoCasos
    ) <> (
        SELECT COUNT(*)
        FROM tmp_casos
    ) THEN
        RAISE EXCEPTION 'Divergência na quantidade de registros.';
    END IF;

    RAISE NOTICE
        'Modelo dimensional atualizado com sucesso.';


END;

$$;


-- =====================================================
-- 11. EXECUÇÃO DA PROCEDURE
-- =====================================================

-- Executar após a criação das tabelas e importação
-- da base CSV.

CALL atualizar_modelo_anp();


-- =====================================================
-- 12. VALIDAÇÃO DOS RESULTADOS
-- =====================================================

SELECT COUNT(*) AS registros_tabela_fato
FROM fatoCasos;


SELECT

    SUM(total_casos) AS total_casos,

    SUM(total_fechados) AS casos_fechados,

    SUM(total_abertos) AS casos_abertos,

    SUM(total_yes) AS resolucoes_positivas,

    SUM(total_no) AS resolucoes_negativas

FROM fatoCasos;


-- =====================================================
-- FIM DO SCRIPT
-- SQL | PostgreSQL | Business Intelligence
-- =====================================================
