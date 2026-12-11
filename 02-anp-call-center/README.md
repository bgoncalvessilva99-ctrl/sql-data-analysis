# 📊 ANP Call Center — Análise de Performance Operacional

## 🎯 Objetivo do projeto

Desenvolver uma solução analítica utilizando SQL e PostgreSQL para modelagem dimensional de uma base de atendimentos de Call Center, permitindo a construção de indicadores operacionais, automatização do processamento de dados e desenvolvimento de um dashboard gerencial.

## 🛠️ Ferramentas e tecnologias

- SQL
- PostgreSQL 18
- pgAdmin 4
- Microsoft Excel
- Modelagem Dimensional (Star Schema)
- Stored Procedures

## 🗃️ Estrutura e modelagem de dados

O projeto foi desenvolvido a partir de uma base de 32.957 registros de atendimento, estruturada em um modelo dimensional para facilitar a análise dos indicadores operacionais.

### Tabela fato

- fatoCasos

### Dimensões do modelo

- Funcionário
- Supervisor
- Calendário
- Motivo do atendimento
- Status
- Canal de entrada
- País

## ⚙️ Etapas do desenvolvimento

1. Importação da base de dados CSV no PostgreSQL.
2. Estruturação da tabela de origem.
3. Criação das tabelas dimensão.
4. Desenvolvimento da tabela fato.
5. Consolidação dos indicadores operacionais.
6. Desenvolvimento de Stored Procedure para atualização do modelo.
7. Validação da execução da procedure.
8. Construção do dashboard gerencial em Excel.

## 📈 Indicadores analisados

- Percentual de resolução.
- Total de casos fechados.
- Total de casos abertos.
- Tempo médio de atualização.
- Tempo médio de fechamento.
- Distribuição de atendimentos por canal.
- Distribuição de atendimentos por país.

## 📊 Resultados obtidos

| Indicador | Resultado |
|---|---:|
| Total de registros de atendimento | 32.957 |
| Casos fechados | 30.952 |
| Casos abertos | 2.005 |
| Percentual de resolução informado | 63% |
| Tempo médio de atualização | 38,37 horas |
| Tempo médio de fechamento | 30,68 horas |
| Registros na tabela fato | 26.842 |
| Atendimentos via chat | 29.049 |
| Atendimentos via e-mail | 3.908 |

## 💡 Principais insights

- Aproximadamente 94% dos registros correspondem a casos fechados.
- O chat representa aproximadamente 88% dos atendimentos.
- O Brasil concentra o maior volume de atendimentos entre os países destacados no dashboard.
- Os indicadores de tempo permitem acompanhar a eficiência operacional e identificar oportunidades de melhoria.

## 🔍 Qualidade de dados e validações

- Validação da quantidade de registros.
- Verificação da execução da Stored Procedure.
- Conferência dos indicadores operacionais.
- Necessidade de validação da unicidade dos identificadores dos casos.
- Distinção entre percentual de resolução e percentual de fechamento.

## 📷 Dashboard operacional

Dashboard desenvolvido em Microsoft Excel para acompanhamento dos principais indicadores de desempenho da operação de Call Center.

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
- Análise de desempenho operacional
- Construção de dashboards gerenciais

## 📌 Conclusão

O projeto demonstra a aplicação prática de conceitos de banco de dados, modelagem dimensional e Business Intelligence em um cenário de análise de performance operacional.

A integração entre SQL, PostgreSQL e Excel possibilitou a transformação de dados de atendimento em informações gerenciais para apoiar a tomada de decisões.

---

**Desenvolvido por Bruno Gonçalves da Silva**

Projeto educacional de portfólio desenvolvido em junho de 2026, com foco em Business Intelligence e Performance Analytics.
