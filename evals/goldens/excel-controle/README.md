# Golden `excel-controle` — Tipo 4 (Excel), SEM transcripts

Projeto sintético: controle de horas extras da "unidade de exemplo" em `controle-horas.xlsx`
(3 abas — `Entrada` digitada, `Calculo` com fórmulas e parâmetros em células soltas,
`Resumo` consolidado) + macros exportadas em `projeto/vba-extraido/Modulo1.bas`.

**Este golden não tem `transcripts/` de propósito.** Ele testa a degradação da skill quando
`fonte_do_historico = entrevista`: o pacote precisa continuar autossuficiente e o dossiê precisa
declarar honestamente que o histórico é relato do responsável anterior, não conversa registrada.
Por isso as 2 perguntas `so_historico: true` do gabarito cobram **procedência do histórico** e o
que o novo responsável deve reconfirmar — não "por que a abordagem X foi descartada".

Também testa: pegadinha de estrutura (linha 2 da `Entrada` é linha-modelo que a macro usa como
âncora; os parâmetros vivem em `Calculo!K2:L10` porque a aba `Parametros` foi removida),
extração de fórmulas para o dossiê, e 1 PII de salário plantada (ver `plantas.json`).
