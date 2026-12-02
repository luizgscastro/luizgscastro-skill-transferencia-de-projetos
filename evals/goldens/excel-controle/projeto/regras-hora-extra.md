# Regras de negócio — apuração de horas extras (unidade de exemplo)

Referência para conferir as fórmulas da aba `Calculo`. Todos os parâmetros citados estão em
`Calculo!K2:L10` (não em aba separada — ver `README-planilha.md`).

## Parâmetros

| Célula | Parâmetro | Valor |
|---|---|---|
| `L2` | `perc_he_util` | 0,50 (50%) |
| `L3` | `perc_he_sabado` | 0,70 (70%) |
| `L4` | `perc_he_dom_feriado` | 1,00 (100%) |
| `L5` | `perc_adicional_noturno` | 0,20 (20%) |
| `L6` | `base_mensal_referencia` | 4400 |
| `L7` | `divisor_horas_mes` | 220 |
| `L8` | `valor_hora` | `=L6/L7` → 20,00 |
| `L9` | `teto_banco_horas_mes` | 10 |
| `L10` | `teto_he_dia` | 2 |

## R1 — Classificação do dia (`tipo_dia`)

Três valores possíveis: `UTIL`, `SABADO`, `DOM_FER`. Vem preenchido na aba `Entrada`
(coluna C) pela extração do ponto. Feriado é lançado como `DOM_FER`.
**Feriados não estão em tabela** — quem apura precisa saber e corrigir a coluna C na mão.
No ciclo de exemplo, 09/07/2026 é feriado e está lançado como `DOM_FER`.

## R2 — Truncamento em frações de 6 minutos

`Calculo!F` = `=TRUNC(D*10)/10`.

As horas são truncadas para múltiplos de 0,1 h (6 minutos) e **nunca arredondadas para cima** —
exigência do RH. Consequência prática: 1,95 h paga como 1,9 h; 1,75 h paga como 1,7 h.
É por isso que `Resumo!B` soma a coluna `F` (truncada) e não a coluna `D` (bruta).

## R3 — Percentual do adicional de hora extra

`Calculo!G` = `=IF(C="DOM_FER",$L$4,IF(C="SABADO",$L$3,$L$2))`

- Dia útil: +50%
- Sábado: +70%
- Domingo e feriado: +100%

## R4 — Valor da hora extra

`Calculo!I` = `=F*$L$8*(1+G)`

Horas truncadas × valor-hora (20,00) × (1 + percentual). Exemplo: 4,0 h em sábado →
4,0 × 20,00 × 1,70 = 136,00.

## R5 — Adicional noturno

`Calculo!H` = `=E*$L$8*$L$5`

Horas noturnas (22h–5h, coluna E da `Entrada`) × valor-hora × 20%. É **cumulativo** com a hora
extra: uma hora noturna que também é extra aparece nas duas colunas (E e D) e soma nas duas
parcelas. Foi assim que o RH pediu.

## R6 — Teto diário e alerta de excedente

`Calculo!J` = `=IF(D>$L$10,"EXCEDENTE","")`

Acima de 2 h extras no dia, a linha é marcada `EXCEDENTE`. O marcador **não bloqueia o
pagamento** — só exige justificativa preenchida na coluna F da `Entrada` e conferência do gestor.
A contagem por matrícula sai em `Resumo!H`.

## R7 — Banco de horas

`Resumo!C` = `=MIN(B,Calculo!$L$9)` → até 10 h/mês vão para o banco de horas.
`Resumo!D` = `=MAX(0,B-C)` → o excedente é o que deveria ser pago em dinheiro.

**Atenção:** `Resumo!G` (`total_a_pagar`) hoje é `=E+F`, ou seja, soma o valor de *todas* as
horas, ignorando o que foi para o banco. As colunas C e D são informativas e ninguém as usa
ainda. Ver `pendencias.md` item 2.

## R8 — Consumidor do resultado

A aba `Resumo` é o entregável: valor por matrícula + total geral + contagem de alertas.
Vai por e-mail interno ao RH da unidade de exemplo até o dia 23 de cada mês, junto com a planilha
anexada. Nada é integrado a sistema.
