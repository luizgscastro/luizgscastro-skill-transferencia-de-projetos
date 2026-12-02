# Painel de Produção — unidade de exemplo

Dashboard Power BI de apontamento de horas de produção da unidade de exemplo.
Público: coordenação de PCP (solicitante) e gerência da unidade.
Usado na reunião semanal de produção (terças, 09:00).

## Conteúdo desta pasta

| Caminho | O que é |
|---|---|
| `dashboard-producao.pbix.txt` | placeholder do relatório (no projeto real, o binário `.pbix`) |
| `dax/medidas.dax` | medidas do modelo, versionadas em texto — fonte de verdade para revisão |
| `model/documentacao-modelo.md` | tabelas, relacionamentos, calendário fiscal do período fiscal, refresh e validação |
| `fontes/apoio-metas.csv` | metas de horas por centro de custo e mês fiscal (planilha do PCP) |
| `fontes/dcalendario-fiscal.csv` | dCalendario fiscal (amostra dos dias de virada 20/21) |
| `tema/tema-visual.json` | tema visual aplicado no relatório |

## Antes de mexer

Leia `model/documentacao-modelo.md` seção 3 (calendário fiscal) e seção 5 (número de
validação). Alterar medida sem revalidar contra o relatório PCP-04 do ERP não é
aceito pelo PCP.
