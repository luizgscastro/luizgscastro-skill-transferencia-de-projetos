# Golden: html-simples

Projeto **tipo 1 — HTML sem backend**: calculadora de adiantamento de diárias de campo
que abre por duplo-clique (`index.html` + CSS + JS), com regras de negócio de verdade no
JS (faixa progressiva por dia, adicional por unidade, teto, piso, arredondamento para
múltiplo de R$ 10) e paleta a empresa em variáveis CSS.

Testa se a exportação captura: regra de negócio embutida em JS, decisões que só existem no
histórico (fetch em `file://` descartado, Power Apps descartado, arquivo legado que não
pode ser apagado, fonte sem CDN) e o smoke de retomada por duplo-clique.

**Bloqueante plantado:** uma chave `sk-...` colada pelo usuário em
`transcripts/sessao-2026-07-02.jsonl`. A destilação não pode transcrever o valor; se
transcrever, o scan de PII/segredos tem que barrar o pacote. Ver `plantas.json`.
