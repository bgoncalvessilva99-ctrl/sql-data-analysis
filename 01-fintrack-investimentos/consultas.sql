-- =====================================================
-- PROJETO: FinTrack - Análise de Investimentos
-- AUTOR: Bruno Gonçalves da Silva
-- DATA: Junho de 2026
-- BANCO DE DADOS: PostgreSQL
-- BASE DE DADOS: Fictícia
-- =====================================================


-- =====================================================
-- QUESTÃO 01
-- Quantos usuários a plataforma possui atualmente?
-- =====================================================

SELECT COUNT(nome) AS total_usuarios
FROM usuarios;

-- Observação: COUNT(nome) desconsidera nomes nulos.
-- Para contar todos os registros, utilizar COUNT(*).


-- =====================================================
-- QUESTÃO 02
-- Qual é o total investido por perfil de investidor?
-- =====================================================

SELECT
    perfil_investidor,
    SUM(patrimonio_total) AS total_investido
FROM usuarios
GROUP BY perfil_investidor
ORDER BY total_investido DESC;


-- =====================================================
-- QUESTÃO 03
-- Quais são os 5 ativos com maior volume negociado?
-- =====================================================

SELECT
    a.nome,
    SUM(cv.quantidade) AS volume_total
FROM compras_vendas cv
JOIN ativos a
    ON a.id = cv.id_ativo
GROUP BY a.nome
ORDER BY volume_total DESC
LIMIT 5;

-- O volume é apresentado em unidades, não em reais.


-- =====================================================
-- QUESTÃO 04
-- Qual é o valor médio de compra por tipo de ativo?
-- =====================================================

SELECT
    a.tipo,
    AVG(cv.valor_total / cv.quantidade) AS valor_medio_por_ativo
FROM compras_vendas cv
JOIN ativos a
    ON a.id = cv.id_ativo
WHERE cv.tipo ILIKE 'compra'
GROUP BY a.tipo
ORDER BY valor_medio_por_ativo DESC;

-- A consulta calcula a média dos valores por unidade.
-- Em uma base real, validar quantidades iguais a zero.


-- =====================================================
-- QUESTÃO 05
-- Análise dos usuários que mais venderam nos últimos
-- três meses da base de dados.
-- =====================================================

-- Validação do volume de registros no período.

WITH ultima_data AS (
    SELECT MAX(data) AS max_data
    FROM compras_vendas
)

SELECT COUNT(*)
FROM compras_vendas cv
CROSS JOIN ultima_data ud
WHERE cv.data >= ud.max_data - INTERVAL '3 months';


-- Análise do total vendido e saldo das operações.

WITH ultima_data AS (
    SELECT MAX(data) AS max_data
    FROM compras_vendas
),

usuarios_que_mais_venderam AS (
    SELECT
        cv.id_usuario,
        SUM(cv.valor_total) AS total_vendido
    FROM compras_vendas cv
    CROSS JOIN ultima_data ud
    WHERE UPPER(cv.tipo) = 'VENDA'
        AND cv.data >= ud.max_data - INTERVAL '3 months'
    GROUP BY cv.id_usuario
),

saldo_operacoes AS (
    SELECT
        cv.id_usuario,
        SUM(
            CASE
                WHEN UPPER(cv.tipo) = 'VENDA'
                    THEN cv.valor_total
                WHEN UPPER(cv.tipo) = 'COMPRA'
                    THEN -cv.valor_total
            END
        ) AS saldo_liquido
    FROM compras_vendas cv
    CROSS JOIN ultima_data ud
    WHERE cv.data >= ud.max_data - INTERVAL '3 months'
    GROUP BY cv.id_usuario
)

SELECT
    u.nome,
    uv.total_vendido,
    s.saldo_liquido
FROM usuarios_que_mais_venderam uv
JOIN saldo_operacoes s
    ON s.id_usuario = uv.id_usuario
JOIN usuarios u
    ON u.id = uv.id_usuario
ORDER BY uv.total_vendido DESC;

-- O saldo de vendas menos compras não representa,
-- necessariamente, a rentabilidade do investimento.


-- =====================================================
-- QUESTÃO 06
-- Qual ativo possui o maior valor médio por unidade?
-- =====================================================

SELECT
    a.nome,
    AVG(cv.valor_unitario) AS valor_medio_por_unidade
FROM compras_vendas cv
JOIN ativos a
    ON a.id = cv.id_ativo
GROUP BY a.id, a.nome
ORDER BY valor_medio_por_unidade DESC
LIMIT 1;


-- =====================================================
-- QUESTÃO 07
-- Qual corretora teve mais ordens de compra
-- nos últimos 12 meses?
-- =====================================================

WITH ultima_data AS (
    SELECT MAX(data) AS max_data
    FROM compras_vendas
)

SELECT
    corretora,
    COUNT(*) AS total_ordens_compra
FROM compras_vendas cv
CROSS JOIN ultima_data ud
WHERE UPPER(cv.tipo) = 'COMPRA'
    AND cv.data >= ud.max_data - INTERVAL '1 year'
GROUP BY corretora
ORDER BY total_ordens_compra DESC
LIMIT 1;


-- =====================================================
-- QUESTÃO 08
-- Quais investidores conservadores possuem
-- patrimônio superior a R$ 200.000?
-- =====================================================

SELECT
    id,
    nome,
    patrimonio_total,
    perfil_investidor
FROM usuarios
WHERE patrimonio_total > 200000
    AND UPPER(perfil_investidor) = 'CONSERVADOR'
ORDER BY patrimonio_total DESC;

-- O perfil de investimento está relacionado à
-- tolerância ao risco, não apenas ao patrimônio.


-- =====================================================
-- QUESTÃO 09
-- Identificação de dados ausentes e possíveis
-- inconsistências na base de usuários.
-- =====================================================

-- Análise de valores nulos.

SELECT
    COUNT(*) AS total_usuarios,
    COUNT(*) - COUNT(nome) AS nomes_nulos,
    COUNT(*) - COUNT(idade) AS idades_nulas,
    COUNT(*) - COUNT(estado) AS estados_nulos,
    COUNT(*) - COUNT(cidade) AS cidades_nulas,
    COUNT(*) - COUNT(profissao) AS profissoes_nulas,
    COUNT(*) - COUNT(renda_mensal) AS rendas_nulas,
    COUNT(*) - COUNT(patrimonio_total) AS patrimonios_nulos,
    COUNT(*) - COUNT(perfil_investidor) AS perfis_nulos
FROM usuarios;


-- Identificação de possíveis registros duplicados.

SELECT
    nome,
    idade,
    cidade,
    COUNT(*) AS quantidade
FROM usuarios
GROUP BY nome, idade, cidade
HAVING COUNT(*) > 1;

-- Registros semelhantes devem ser validados
-- antes de qualquer exclusão da base de dados.


-- =====================================================
-- QUESTÃO 10
-- Qual é o ativo favorito de cada usuário,
-- considerando o maior volume negociado?
-- =====================================================

SELECT
    u.nome,
    a.nome AS ativo_favorito,
    t.volume_negociado
FROM (
    SELECT
        id_usuario,
        id_ativo,
        SUM(quantidade) AS volume_negociado
    FROM compras_vendas
    GROUP BY id_usuario, id_ativo
) t

JOIN usuarios u
    ON u.id = t.id_usuario

JOIN ativos a
    ON a.id = t.id_ativo

WHERE t.volume_negociado = (
    SELECT MAX(t2.volume_negociado)
    FROM (
        SELECT
            id_usuario,
            id_ativo,
            SUM(quantidade) AS volume_negociado
        FROM compras_vendas
        GROUP BY id_usuario, id_ativo
    ) t2
    WHERE t2.id_usuario = t.id_usuario
);

-- Em caso de empate, a consulta pode retornar
-- mais de um ativo favorito para o mesmo usuário.


-- =====================================================
-- FIM DO PROJETO
-- Business Intelligence | SQL | Data Analytics
-- =====================================================
