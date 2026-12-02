# Destilação do histórico de conversas (Claude Code)

Fonte primária do `historico-decisoes.md`: os transcripts locais das sessões do Claude Code sobre o projeto. A entrevista (passo 3 do exportar.md) valida e complementa.

## 1. Localizar os transcripts

**Onde ficam:** `~/.claude/projects/<slug>/*.jsonl` — um arquivo por sessão, nomeado pelo id da sessão.
No Windows: `%USERPROFILE%\.claude\projects\<slug>\`.

**Como o slug é formado:** o caminho absoluto da pasta do projeto com todo caractere fora de `[A-Za-z0-9]` substituído por `-`. Exemplo: `C:\Users\<usuario>\Dev\001 - Projeto Padrão` → `C--Users--usuario--Dev-001---Projeto-Padr-o` (acentos também viram `-`).

**Procedimento:**
1. Se o exportador informou um caminho de transcripts (parâmetro `-TranscriptsPath` do script, ou em conversa): use-o.
2. Senão, calcule o slug e procure a pasta. Atalho: `scripts/localizar-transcripts.ps1 -ProjectPath <pasta-do-projeto>`.
3. Se o slug calculado não existir, liste as pastas de `~/.claude/projects/` e procure match pelo fim do nome (o projeto pode ter sido movido). Em dúvida, mostre os candidatos ao exportador e pergunte.
4. Nada encontrado → **degradação declarada**: siga sem transcripts, a entrevista vira a fonte principal, manifest recebe `fonte_do_historico: entrevista`.

**Validação de correspondência (obrigatória com `-TranscriptsPath` ou match por heurística):** abra 1 transcript e confira se ele menciona arquivos/termos do projeto atual. Se não bater, avise o exportador e não use — transcript de outro projeto contamina o dossiê.

## 2. Formato dos arquivos (calibrado contra transcript real em 2026-08-03)

Cada linha é um JSON independente. Campos relevantes:

| Campo | Uso |
|---|---|
| `type` | Filtre: **`user`** e **`assistant`** são as mensagens. Ignore `attachment`, `queue-operation`, `last-prompt`, `custom-title`, `mode`, `system`, `summary` |
| `isSidechain` | `true` = conversa de subagente. Use só `false` para a linha principal |
| `timestamp` | Ordenação e datação de decisões |
| `message.content` | Em `user`: string ou array de blocos. Em `assistant`: array de blocos — aproveite os blocos `{"type":"text"}`; **ignore blocos `thinking` e `tool_use`** (volume e ruído) |

**Robustez:** o formato é interno do Claude Code e pode mudar. Se o parse falhar ou a estrutura for irreconhecível: trate como "transcripts ausentes", declare a causa no dossiê (`historico-decisoes.md`: "transcripts presentes mas em formato não reconhecido — histórico baseado em entrevista") e siga. **Nunca deixe a exportação quebrar por causa disso.**

## 3. Processo de destilação

1. Ordene as sessões da mais recente para a mais antiga.
2. **Orçamento:** se houver mais de ~20 sessões ou ~50 MB, destile as N mais recentes que couberem com folga e **declare o corte** no dossiê ("destiladas as 15 sessões mais recentes de 43; as anteriores a <data> não foram cobertas").
3. Leia incrementalmente (nunca o arquivo inteiro de uma vez em arquivos grandes — use leitura paginada).
4. De cada sessão, extraia para o rascunho:
   - **Decisões** — o que foi decidido e POR QUÊ (ex.: "escolhido X em vez de Y porque...")
   - **Regras de negócio** ditas em conversa (condições, fórmulas, exceções, prazos)
   - **Tentativas descartadas** — abordagens testadas e abandonadas, com o motivo (evita o receptor repetir o erro)
   - **Pendências e promessas** — "depois faço X", "falta Y", "quando Z responder"
   - **Pessoas e sistemas citados** — quem pediu, quem valida, integrações
5. Consolide em `historico-decisoes.md` (template em `templates/dossie/`), agrupado por tema, cada item datado quando possível.

## 4. Regra de ouro — credenciais citadas em conversa

Transcripts frequentemente contêm segredos colados pelo usuário ("a senha é...", "usa o token sk-..."). **NUNCA transcreva o valor literal** para o dossiê:
- Substitua por `<credencial: obter com o dono/TI>` no texto destilado.
- Acrescente o item à lista "acessos a obter" do `como-rodar.md` (o QUE é a credencial e COM QUEM obter — nunca o valor).

Este é um dos motivos de o scan final (passo 7 do exportar.md) varrer também `_handoff/` — mas a regra aqui é a primeira barreira.

## 5. Registrar a proveniência

No `manifest.json`:
- `fonte_do_historico`: `transcripts` | `entrevista` | `mista`
- `claude_code_versao_origem`: se disponível (campo `version` nas linhas do JSONL); senão `null`
- No `historico-decisoes.md`, cabeçalho declara: quantas sessões destiladas, período coberto, cortes.
