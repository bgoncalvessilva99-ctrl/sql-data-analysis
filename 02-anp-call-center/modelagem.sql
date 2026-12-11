-- =====================================================
-- PROJETO: ANP Call Center
-- AUTOR DO PROJETO: Bruno Gonçalves da Silva
-- BANCO DE DADOS: PostgreSQL 18
-- PROJETO ORIGINAL: Junho de 2026
-- BASE DE DADOS: Fictícia
--
-- Script reconstruído posteriormente para o portfólio,
-- com base no relatório técnico e no CSV original.
-- =====================================================


-- =====================================================
-- 01. TABELA DE ORIGEM
-- =====================================================

CREATE TABLE IF NOT EXISTS histCasosTrabalhados (
    id_caso TEXT,
    pais TEXT,
    canal_entrada TEXT,
    status TEXT,
    resolucao TEXT,
    motivo_chamador TEXT,
    nomeagen TEXT,
    nomesupe TEXT,
    data_hora_criacao TEXT,
    data_hora_atualizacao TEXT,
    data_hora_fechamento TEXT
);

-- Importar o arquivo base-casos.csv pelo pgAdmin.
-- Formato: CSV
-- Header: Yes
-- Delimiter: ;
-- Encoding: WIN1252
--
-- Os identificadores são armazenados como texto
-- para evitar conversões numéricas adicionais.
-- As datas serão convertidas na etapa de processamento.


-- =====================================================
-- 02. DIMENSÃO FUNCIONÁRIO
-- =====================================================

CREATE TABLE IF NOT EXISTS dimFuncionario (
    id_funcionario BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    nomeagen TEXT NOT NULL UNIQUE
);


-- =====================================================
-- 03. DIMENSÃO SUPERVISOR
-- =====================================================

CREATE TABLE IF NOT EXISTS dimSupervisor (
    id_supervisor BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    nomesupe TEXT NOT NULL UNIQUE
);


-- =====================================================
-- 04. DIMENSÃO CALENDÁRIO
-- =====================================================

CREATE TABLE IF NOT EXISTS dimCalendario (
    id_data BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    data DATE NOT NULL UNIQUE,
    dia INTEGER,
    mes INTEGER,
    ano INTEGER,
    mes_ano TEXT
);


-- =====================================================
-- 05. DIMENSÃO MOTIVO
-- =====================================================

CREATE TABLE IF NOT EXISTS dimMotivo (
    id_motivo BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    motivo_chamador TEXT NOT NULL UNIQUE
);


-- =====================================================
-- 06. DIMENSÃO STATUS
-- =====================================================

CREATE TABLE IF NOT EXISTS dimStatus (
    id_status BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    status TEXT NOT NULL UNIQUE
);


-- =====================================================
-- 07. DIMENSÃO CANAL
-- =====================================================

CREATE TABLE IF NOT EXISTS dimCanal (
    id_canal BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    canal_entrada TEXT NOT NULL UNIQUE
);


-- =====================================================
-- 08. DIMENSÃO PAÍS
-- =====================================================

CREATE TABLE IF NOT EXISTS dimPais (
    id_pais BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    pais TEXT NOT NULL UNIQUE
);


-- =====================================================
-- 09. TABELA FATO
-- =====================================================

CREATE TABLE IF NOT EXISTS fatoCasos (

    id_data BIGINT NOT NULL,
    id_funcionario BIGINT NOT NULL,
    id_supervisor BIGINT NOT NULL,
    id_motivo BIGINT NOT NULL,
    id_status BIGINT NOT NULL,
    id_canal BIGINT NOT NULL,
    id_pais BIGINT NOT NULL,

    total_casos BIGINT NOT NULL,
    total_fechados BIGINT NOT NULL,
    total_abertos BIGINT NOT NULL,
    total_yes BIGINT NOT NULL,
    total_no BIGINT NOT NULL,

    tempo_medio_atualizacao_horas NUMERIC,
    tempo_medio_fechamento_horas NUMERIC,

    -- Contadores auxiliares para médias ponderadas.
    qtd_atualizacoes_validas BIGINT NOT NULL,
    qtd_fechamentos_validos BIGINT NOT NULL,

    PRIMARY KEY (
        id_data,
        id_funcionario,
        id_supervisor,
        id_motivo,
        id_status,
        id_canal,
        id_pais
    ),

    FOREIGN KEY (id_data)
        REFERENCES dimCalendario(id_data),

    FOREIGN KEY (id_funcionario)
        REFERENCES dimFuncionario(id_funcionario),

    FOREIGN KEY (id_supervisor)
        REFERENCES dimSupervisor(id_supervisor),

    FOREIGN KEY (id_motivo)
        REFERENCES dimMotivo(id_motivo),

    FOREIGN KEY (id_status)
        REFERENCES dimStatus(id_status),

    FOREIGN KEY (id_canal)
        REFERENCES dimCanal(id_canal),

    FOREIGN KEY (id_pais)
        REFERENCES dimPais(id_pais)

);


-- =====================================================
-- 10. ÍNDICES AUXILIARES
-- =====================================================

CREATE INDEX IF NOT EXISTS idx_fato_funcionario
ON fatoCasos(id_funcionario);

CREATE INDEX IF NOT EXISTS idx_fato_supervisor
ON fatoCasos(id_supervisor);

CREATE INDEX IF NOT EXISTS idx_fato_status
ON fatoCasos(id_status);

CREATE INDEX IF NOT EXISTS idx_fato_canal
ON fatoCasos(id_canal);

CREATE INDEX IF NOT EXISTS idx_fato_pais
ON fatoCasos(id_pais);

CREATE INDEX IF NOT EXISTS idx_fato_motivo
ON fatoCasos(id_motivo);


-- =====================================================
-- 11. VALIDAÇÃO DA ESTRUTURA
-- =====================================================

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
    AND table_type = 'BASE TABLE'
ORDER BY table_name;


-- Validação da quantidade de registros após importação.

SELECT COUNT(*) AS total_registros
FROM histCasosTrabalhados;


-- =====================================================
-- FIM DO SCRIPT DE MODELAGEM
-- Business Intelligence | SQL | Star Schema
-- =====================================================
