# Pendências — Controle de Horas Extras (unidade de exemplo)

Estado em 20/07/2026. O ciclo 21/06–20/07/2026 já foi apurado e enviado ao RH.
O próximo fechamento (21/07–20/08/2026) ainda não foi rodado.

## 1. Valor-hora por matrícula (prioridade alta)

Hoje a planilha usa um único `valor_hora` de 20,00 (`Calculo!L8` = 4400/220) para todas as
matrículas. Quem tem base maior sai subestimado. O caminho pensado era uma aba `Cadastro`
(matrícula → valor-hora) e trocar `$L$8` por um `PROCV`. **Não foi feito** porque a aba traria
dado sensível de pessoas para dentro de uma planilha que circula por e-mail — precisa de decisão
de quem cuida de LGPD antes.

## 2. `total_a_pagar` ignora o banco de horas (prioridade alta)

`Resumo!G` = `=E+F`. Deveria pagar só as horas acima do teto de 10 h (`Resumo!D`), mas paga
tudo. Impacto: no ciclo de exemplo, 4 das 5 matrículas ficaram abaixo de 10 h e não deveriam
ter gerado pagamento nenhum. **Ninguém do RH reclamou até agora** — provavelmente porque o
banco de horas ainda não está valendo formalmente na unidade de exemplo. Confirmar antes de corrigir:
corrigir sem confirmar reduz o pagamento de quase todo mundo.

## 3. Recriar a aba `Parametros`

Os parâmetros vivem em `Calculo!K2:L10` desde maio/2026. Funciona, mas qualquer pessoa que
insira coluna na aba `Calculo` derruba as referências `$L$n`. Recriar a aba `Parametros` com
nomes definidos (named ranges) resolveria de vez.

## 4. Tabela de feriados

`tipo_dia` é digitado/corrigido à mão. Já aconteceu de um feriado passar como `UTIL` e pagar
50% em vez de 100%. Falta uma lista de feriados e um `PROCV` na coluna C da `Entrada`.

## 5. Validação de matrícula inexistente

`ValidarEntrada` só checa formato (`A-` + 4 dígitos) e limites de horas. Não confere se a
matrícula existe de fato. Matrícula digitada errada some do `Resumo` silenciosamente, porque o
`SUMIF` simplesmente não acha.

## 6. Macro sem tratamento de erro

`ConsolidarApontamentos` não tem `On Error`. Se a aba `Calculo` estiver protegida, a macro morre
no meio e deixa a planilha inconsistente. Rodar sempre com backup do arquivo.

## Acessos que o novo responsável precisa

- Acesso ao relatório do relógio de ponto (quem libera: TI da unidade de exemplo, via chamado).
- Estar na lista de distribuição do fechamento junto ao RH da unidade de exemplo.
