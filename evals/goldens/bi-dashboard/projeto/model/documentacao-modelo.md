# Modelo semântico — Painel de Produção (unidade de exemplo)

Arquivo: `dashboard-producao.pbix` (Import). Última revisão desta doc: 2026-07-02.

## 1. Tabelas

### Fatos

| Tabela | Grão | Linhas (jun/2026) | Origem |
|---|---|---|---|
| `fApontamento` | 1 linha por apontamento de hora (recurso x ordem x dia) | ~412.000 | SQL Server `SRV-BI-ALFA` / view `dbo.vw_apontamento_producao` |
| `fMeta` | 1 linha por centro de custo x mês fiscal | 72 | `fontes/apoio-metas.csv` (planilha do PCP) |

Colunas relevantes de `fApontamento`: `DataApontamento`, `RecursoID`, `CentroCustoID`,
`OrdemProducao`, `HorasApontadas`, `TipoApontamento` (`NORMAL` \| `RETRABALHO` \| `SETUP`),
`StatusApontamento` (`VALIDADO` \| `PENDENTE` \| `REJEITADO`), `MetaHoras`.

> `fApontamento[MetaHoras]` está **congelada desde 2025** e não é usada por nenhuma
> medida. A meta vigente vem de `fMeta`. Não recriar visual sobre essa coluna.

### Dimensões

| Tabela | Chave | Origem |
|---|---|---|
| `dCalendario` | `Data` | **CSV importado** — `fontes/dcalendario-fiscal.csv` (não é DAX) |
| `dRecurso` | `RecursoID` | SQL Server, `dbo.recurso` |
| `dCentroCusto` | `CentroCustoID` | SQL Server, `dbo.centro_custo` |
| `dCapacidade` | `RecursoID` + `MesFiscalID` | SQL Server, `dbo.capacidade_turno` |
| `_Medidas` | — | tabela vazia, só organiza as medidas |

## 2. Relacionamentos

```
dCalendario[Data]         1 --- *  fApontamento[DataApontamento]      (ativo, 1:*, single)
dRecurso[RecursoID]       1 --- *  fApontamento[RecursoID]            (ativo, 1:*, single)
dCentroCusto[CCID]        1 --- *  fApontamento[CentroCustoID]        (ativo, 1:*, single)
dCentroCusto[CCID]        1 --- *  fMeta[CentroCustoID]               (ativo, 1:*, single)
dCalendario[MesFiscalID]  1 --- *  fMeta[MesFiscalID]                 (ativo, 1:*, single)
dRecurso[RecursoID]       1 --- *  dCapacidade[RecursoID]             (ativo, 1:*, single)
dCalendario[MesFiscalID]  * --- *  dCapacidade[MesFiscalID]           (MUITOS-PARA-MUITOS)
```

O relacionamento `dCalendario` x `dCapacidade` é **muitos-para-muitos** porque
`dCapacidade` está no grão de mês fiscal e `dCalendario` no grão de dia. Por isso
`[Horas Disponíveis]` usa `REMOVEFILTERS ( fApontamento )` — sem isso o denominador
vaza contexto da fato e a eficiência sai errada em drill diário.

Não há relacionamento entre `fApontamento` e `fMeta` (fato-fato). O cruzamento é
sempre pelas dimensões.

## 3. Calendário fiscal a empresa — 21 a 20

`dCalendario` não é gerada por `CALENDAR`/`CALENDARAUTO`. É um CSV mantido pelo PCP,
com uma linha por dia e as colunas:

| Coluna | Significado |
|---|---|
| `Data` | data civil |
| `MesFiscal` | rótulo, ex.: `2026-06` = período de **21/05/2026 a 20/06/2026** |
| `MesFiscalID` | inteiro **sequencial** (1..N) — usado para deslocar mês (`-1`) |
| `AnoFiscal` | ano do mês fiscal (não o ano civil) |
| `DiaUtil` | 1/0 |
| `HorasCalendario` | 24 por dia — legado, usado só pela medida obsoleta |

Regra de fechamento: o mês fiscal fecha no dia 20; a validação de apontamento
(`StatusApontamento`) só termina no dia 22. Ou seja, **entre 21 e 22 o mês recém-fechado
ainda muda de número**. Não distribuir número fechado antes do dia 23.

## 4. Atualização

- Workspace: `BI - Produção Alfa` (Power BI Service), app `Produção Alfa`.
- Refresh agendado: 06:00 e 13:00 (fuso Brasília), via gateway `GW-BI-ALFA-01`.
- Conta de serviço do gateway: `svc_bi_alfa` — credencial **não** acompanha o pacote;
  solicitar acesso à TI via chamado no service desk.
- `fontes/apoio-metas.csv` e `fontes/dcalendario-fiscal.csv` ficam na biblioteca do
  SharePoint do PCP (pasta `PCP/BI/apoio`) — o pacote leva a cópia local usada em dev.
- Falha recorrente: quando o PCP salva a planilha de metas com coluna renomeada, o
  refresh quebra em "column not found". Conferir cabeçalho antes de reprocessar.

## 5. Validação após atualizar

Número de referência: **Horas Apontadas do mês fiscal `2026-06` = 18.400 h**,
que deve bater com o relatório **PCP-04** do ERP (mesmo período 21/05 a 20/06).
Se divergir mais de 0,5%, a carga está errada — não publicar.
