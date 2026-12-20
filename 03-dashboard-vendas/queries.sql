-- =============================================
-- PROJETO 03 - DASHBOARD DE VENDAS
-- Autor: Bruno Gonçalves da Silva
-- Banco de dados: PostgreSQL
-- =============================================


-- =============================================
-- QUERY 01 - Indicadores comerciais mês a mês
-- Receita, leads, vendas, conversão e ticket médio
-- =============================================

WITH leads AS (
    SELECT
        DATE_TRUNC('month', visit_page_date)::DATE AS visit_page_month,
        COUNT(*) AS visit_page_count
    FROM sales.funnel
    GROUP BY visit_page_month
    ORDER BY visit_page_month
),

payments AS (
    SELECT
        DATE_TRUNC('month', fun.paid_date)::DATE AS paid_month,
        COUNT(fun.paid_date) AS paid_count,
        SUM(pro.price * (1 + fun.discount)) AS receita
    FROM sales.funnel AS fun
    LEFT JOIN sales.products AS pro
        ON fun.product_id = pro.product_id
    WHERE fun.paid_date IS NOT NULL
    GROUP BY paid_month
    ORDER BY paid_month
)

SELECT
    leads.visit_page_month AS "mês",
    leads.visit_page_count AS "leads (#)",
    payments.paid_count AS "vendas (#)",
    (payments.receita / 1000) AS "receita (k, R$)",
    (payments.paid_count::FLOAT / leads.visit_page_count::FLOAT) AS "conversão (%)",
    (payments.receita / payments.paid_count / 1000) AS "ticket médio (k, R$)"
FROM leads
LEFT JOIN payments
    ON leads.visit_page_month = paid_month;


-- =============================================
-- QUERY 02 - Estados que mais venderam
-- Ranking dos 5 estados com mais vendas
-- =============================================

SELECT
    'Brazil' AS país,
    cus.state AS estado,
    COUNT(fun.paid_date) AS "vendas (#)"
FROM sales.funnel AS fun
LEFT JOIN sales.customers AS cus
    ON fun.customer_id = cus.customer_id
WHERE paid_date BETWEEN '2021-08-01' AND '2021-08-31'
GROUP BY país, estado
ORDER BY "vendas (#)" DESC
LIMIT 5;


-- =============================================
-- QUERY 03 - Marcas que mais venderam
-- Ranking das 5 marcas com mais vendas
-- =============================================

SELECT
    pro.brand AS marca,
    COUNT(fun.paid_date) AS "vendas (#)"
FROM sales.funnel AS fun
LEFT JOIN sales.products AS pro
    ON fun.product_id = pro.product_id
WHERE paid_date BETWEEN '2021-08-01' AND '2021-08-31'
GROUP BY marca
ORDER BY "vendas (#)" DESC
LIMIT 5;


-- =============================================
-- QUERY 04 - Lojas que mais venderam
-- Ranking das 5 lojas com mais vendas
-- =============================================

SELECT
    sto.store_name AS loja,
    COUNT(fun.paid_date) AS "vendas (#)"
FROM sales.funnel AS fun
LEFT JOIN sales.stores AS sto
    ON fun.store_id = sto.store_id
WHERE paid_date BETWEEN '2021-08-01' AND '2021-08-31'
GROUP BY loja
ORDER BY "vendas (#)" DESC
LIMIT 5;


-- =============================================
-- QUERY 05 - Visitas por dia da semana
-- Análise do volume de visitas ao site
-- =============================================

SELECT
    EXTRACT('dow' FROM visit_page_date) AS dia_semana,
    CASE
        WHEN EXTRACT('dow' FROM visit_page_date) = 0 THEN 'domingo'
        WHEN EXTRACT('dow' FROM visit_page_date) = 1 THEN 'segunda'
        WHEN EXTRACT('dow' FROM visit_page_date) = 2 THEN 'terça'
        WHEN EXTRACT('dow' FROM visit_page_date) = 3 THEN 'quarta'
        WHEN EXTRACT('dow' FROM visit_page_date) = 4 THEN 'quinta'
        WHEN EXTRACT('dow' FROM visit_page_date) = 5 THEN 'sexta'
        WHEN EXTRACT('dow' FROM visit_page_date) = 6 THEN 'sábado'
        ELSE NULL
    END AS "dia da semana",
    COUNT(*) AS "visitas (#)"
FROM sales.funnel
WHERE visit_page_date BETWEEN '2021-08-01' AND '2021-08-31'
GROUP BY dia_semana
ORDER BY dia_semana;
