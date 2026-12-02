# Regras de negócio — {{NOME_PROJETO}}

<!-- Tudo que o código/planilha não conta sozinho. Fontes: análise dos arquivos (coletor do tipo) + entrevista + destilação. Cada regra em linguagem de negócio, com a localização no projeto quando aplicável. -->

## Regras principais

| # | Regra | Onde está implementada | Origem |
|---|---|---|---|
| 1 | {{ex.: desconto de 5% para pedidos acima de 100 unidades, exceto cliente tipo C}} | {{projeto/src/calculo.js, função aplicarDesconto}} | {{código / entrevista / conversa de DD-MM}} |

## Exceções e casos especiais

- {{exceções que já causaram confusão; casos de borda tratados de propósito}}

## Identidade visual / padrões obrigatórios

{{Para tipo 1: paleta (valores hex), tipografia, o que não pode mudar. Padrão visual §6 se aplicável: cor de destaque a cor de destaque só em destaque, a tipografia definida, contraste WCAG AA. Para outros tipos: formatos de saída obrigatórios, layout de relatório, etc. "Não se aplica" se for o caso.}}

## Integrações e origens de dado

| Sistema/origem | Direção | O que trafega | Observação |
|---|---|---|---|
| {{ex.: SQL Server a empresa, tabela X}} | leitura | {{o quê}} | {{acesso via SSPI — ver como-rodar}} |
