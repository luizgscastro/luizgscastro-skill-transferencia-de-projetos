# Lições aprendidas

Erros já cometidos neste projeto e como não repetir. **Consultar antes de tocar código do mesmo assunto** — errar duas vezes o mesmo erro é falha de processo, não de código.

Nasce vazio. Cada lição vem de um erro real resolvido.

---

## Índice

| # | Lição | Ler antes de |
|---|---|---|
| [01](01-regex-boundary-nao-casa-prefixo-underscore.md) | `\b` em regex de segredo não casa `PREFIXO_PASSWORD=` | mexer em `checar-pii.ps1` ou em qualquer padrão de detecção de segredo/PII |
| [02](02-recopia-da-origem-desfaz-anonimizacao.md) | Compactar recopiando a origem desfaz a anonimização da staging | mexer em `exportar-pacote.ps1` ou na ordem dos passos 7-8 do `exportar.md` |
| [03](03-scan-que-pula-arquivo-em-silencio.md) | Scan que pula arquivo em silêncio atesta o que não verificou — **e o mesmo padrão estava nos 3 scripts** (cópia que falha sem alarme, contagem sem denominador, pasta vazia como sucesso) | escrever qualquer filtro, limite, `Copy-Item` ou contagem dentro de um controle de segurança |

<!-- Ao criar a lição NN, acrescente a linha:
| [NN](NN-slug.md) | <título curto> | <a tarefa em que essa armadilha aparece> |
-->

---

## Quando escrever uma lição

Escreva quando **todas** forem verdade:

1. O erro custou tempo real — mais de trinta minutos perdidos, ou uma quebra em produção.
2. A causa-raiz não era óbvia a partir da mensagem de erro.
3. Você ou outra pessoa pode cair nele de novo.

**Não escreva** para erro de digitação, esquecimento pontual, ou coisa que a mensagem de erro já explicava direito. Índice inflado de lição trivial faz ninguém ler o índice.

---

## Como escrever

Copie [`_modelos/docs/licao.template.md`](../../_modelos/docs/licao.template.md) para `docs/lessons-learned/NN-<slug>.md`, numerando em sequência.

Estrutura:

```
# Lição NN — Título curto

## Sintoma          o que apareceu (mensagem de erro LITERAL — é o índice de busca)
## Contexto         o que estava sendo feito
## Causa-raiz       por que aconteceu de verdade, não o sintoma
## Fix              o que resolveu, com o trecho
## Como evitar      checklist preventivo, verificável
## Sinal de alerta  como reconhecer que está caindo nisso de novo
## Referências      arquivo:linha, lição correlata, fonte externa
```

Depois: registre no índice acima e, se a lição muda como se trabalha num tipo de tarefa, cite-a no `CLAUDE.md`.

---

## O que faz uma lição valer

| Fraca | Forte |
|---|---|
| "Deu erro no binding, corrigi" | "`pull` zera bindings de input de flow; o canvas re-preenche com string concatenada — sintoma é o segundo item vir vazio" |
| "Cuidado com Power Fx" | "`\"\"` dentro de string literal, `\"` em modo expressão; erro aparece como fórmula inválida sem apontar a linha" |
| "Testar antes de publicar" | "Eval PPAPI testa o **draft**; point test exige **publicado** — testar point antes de publicar sempre dá 404" |

A diferença é a causa-raiz e o sintoma reconhecível.
