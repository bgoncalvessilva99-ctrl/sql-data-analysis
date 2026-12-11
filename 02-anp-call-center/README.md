# 📊 ANP Call Center — Análise de Performance Operacional

## 🎯 Objetivo do projeto

Desenvolver uma solução analítica utilizando SQL e PostgreSQL para modelagem dimensional de uma base de atendimentos de Call Center, permitindo a construção de indicadores operacionais, automatização do processamento de dados e desenvolvimento de um dashboard gerencial.

Projeto educacional desenvolvido com uma base de dados inteiramente fictícia, contendo 32.957 registros de atendimento.

## 📷 Visualização do dashboard

![Dashboard ANP Call Center](./dashboard-anp.jpg)

Dashboard desenvolvido em Microsoft Excel para acompanhamento dos principais indicadores de desempenho operacional.

## 🛠️ Ferramentas e tecnologias

- SQL
- PostgreSQL 18
- pgAdmin 4
- PL/pgSQL
- Microsoft Excel
- Modelagem Dimensional (Star Schema)
- Stored Procedures

## 🗃️ Modelagem de dados

O projeto utiliza uma arquitetura dimensional no formato Star Schema, composta por uma tabela fato e sete tabelas dimensão.

### Tabela de origem

- histCasosTrabalhados

### Tabela fato

- fatoCasos

### Tabelas dimensão

- dimFuncionario
- dimSupervisor
- dimCalendario
- dimMotivo
- dimStatus
- dimCanal
- dimPais

## ⚙️ Etapas do desenvolvimento

1. Importação da base CSV no PostgreSQL.
2. Estruturação da tabela de origem.
3. Tratamento e padronização dos dados.
4. Criação das tabelas dimensão.
5. Desenvolvimento da tabela fato.
6. Consolidação dos indicadores operacionais.
7. Desenvolvimento de Stored Procedure para atualização do modelo.
8. Construção do dashboard gerencial em Excel.

## 📈 Indicadores operacionais

| Indicador | Resultado de referência |
|---|---:|
| Total de registros de atendimento | 32.957 |
| Casos fechados | 30.952 |
| Casos abertos | 2.005 |
| Taxa de resolução | 62,64% |
| Taxa de fechamento | 93,92% |
| Tempo médio de atualização | 38,37 horas |
| Tempo médio de fechamento | 30,68 horas |
| Atendimentos via chat | 29.049 |
| Atendimentos via e-mail | 3.908 |
| Atendimentos no Brasil | 20.514 |

## 💡 Principais insights

- Aproximadamente 94% dos registros correspondem a casos fechados.
- O chat representa aproximadamente 88% dos atendimentos.
- O Brasil concentra aproximadamente 62% dos registros da base.
- A taxa de resolução considera apenas respostas válidas, classificadas como YES ou NO.
- Os indicadores de tempo permitem acompanhar a eficiência operacional e identificar oportunidades de melhoria.

## 💻 Conceitos de SQL aplicados

- SELECT, INSERT INTO e CREATE TABLE
- PRIMARY KEY e FOREIGN KEY
- GROUP BY e ORDER BY
- JOIN
- COUNT, SUM e AVG
- FILTER
- COALESCE e NULLIF
- TO_TIMESTAMP
- EXTRACT
- ON CONFLICT
- TRUNCATE
- CREATE INDEX
- CREATE PROCEDURE
- RAISE EXCEPTION
- Tabelas temporárias
- Médias ponderadas
- Agregações condicionais

## 🔄 Automatização do modelo

A Stored Procedure atualizar_modelo_anp() foi estruturada para realizar:

- Tratamento de dados ausentes.
- Padronização das informações.
- Conversão de datas.
- Carregamento das tabelas dimensão.
- Atualização integral da tabela fato.
- Consolidação dos indicadores operacionais.
- Validação da quantidade de registros processados.

## 📂 Arquivos do projeto

| Arquivo | Descrição | Acesso |
|---|---|---|
| Modelagem SQL | Criação das tabelas fato e dimensão | [Visualizar código](./modelagem.sql) |
| Stored Procedure | Automatização da atualização do modelo | [Visualizar código](./procedure.sql) |
| Consultas SQL | Indicadores e análises operacionais | [Visualizar código](./consultas.sql) |
| Base CSV | Base de dados fictícia | [Acessar base](./base-casos.csv) |
| Relatório técnico | Documentação do projeto original | [Visualizar PDF](./relatorio-anp.pdf) |
| Dashboard Excel | Planilha de análise operacional | [Acessar Excel](./dashboard-anp.xlsx) |
| Dashboard PDF | Visualização dos indicadores | [Visualizar PDF](./dashboard-anp.pdf) |

## ▶️ Instruções de execução

1. Criar um banco de dados no PostgreSQL.
2. Executar o arquivo modelagem.sql.
3. Importar o arquivo base-casos.csv para a tabela histCasosTrabalhados.
4. Configurar a importação com cabeçalho e delimitador ponto e vírgula.
5. Executar o arquivo procedure.sql.
6. Executar o arquivo consultas.sql.
7. Comparar os resultados com o dashboard original.

## 🔍 Qualidade de dados e limitações

- Identificação de valores ausentes.
- Tratamento de datas utilizadas como marcadores de ausência.
- Verificação de identificadores repetidos.
- Validação da quantidade de registros entre origem e destino.
- Distinção entre taxa de resolução e taxa de fechamento.
- Utilização de médias ponderadas para consolidação dos indicadores.

Os identificadores presentes na base original possuem limitações de precisão, impedindo garantir a quantidade exata de casos únicos.

## 📝 Nota sobre os scripts SQL

Os scripts SQL originais não foram preservados.

Os arquivos disponibilizados neste repositório foram reconstruídos posteriormente com auxílio de inteligência artificial, utilizando como referência o relatório técnico, a base CSV e o dashboard do projeto original.

Foram acrescentadas melhorias de documentação, integridade dos dados e consultas complementares.

A validação integral dos scripts reconstruídos no PostgreSQL ainda está pendente. Os resultados apresentados correspondem aos indicadores de referência do projeto original.

## 🚀 Competências demonstradas

- Business Intelligence (BI)
- Performance Analytics
- Data Analytics
- SQL e PostgreSQL
- Modelagem dimensional
- Star Schema
- Tabelas fato e dimensão
- Stored Procedures
- Automatização de processos
- Análise de KPIs
- Qualidade de dados
- Análise de desempenho operacional
- Construção de dashboards gerenciais

## 📌 Conclusão

O projeto demonstra a aplicação prática de conceitos de banco de dados, modelagem dimensional e Business Intelligence em um cenário de análise de performance operacional.

A integração entre SQL, PostgreSQL e Excel possibilita transformar dados de atendimento em informações gerenciais para apoiar a tomada de decisões.

---

**Desenvolvido por Bruno Gonçalves da Silva**

Projeto educacional de portfólio desenvolvido em junho de 2026, utilizando exclusivamente dados fictícios.
