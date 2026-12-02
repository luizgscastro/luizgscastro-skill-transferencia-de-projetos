---
date: 2026-08-03
spec: 2026-08-03-skill-transferencia-projetos.md
status: implementado
tipo: ai
versao: 2
evidencia_verificacao: evals/resultados/2026-08-03.md — 5/5 goldens aprovados (83/84 perguntas, 24/24 só-histórico, 5/5 smoke PASSA, 0 segredos vazados). Ressalvas na própria evidência.
gate_rodada_1: NO-GO — ver 2026-08-03-gate-relatorio-v1.md
gate_rodada_2: GO — ver 2026-08-03-gate-relatorio-v2.md (13 atenções residuais = checklist de implementação)
---

# Plano: Skill de Transferência de Projetos (v2 — pós-gate)

## Contexto técnico

- **Produto:** uma pasta de skill portátil (`skills/transferencia-projetos/`) com dois modos: `exportar` e `assumir`.
- **Decisão "skill-first, script-assisted":** o coração são as instruções (SKILL.md + referências); o Claude executa varredura, destilação, checagem e compactação com as ferramentas do ambiente. Scripts PowerShell são **atalho**, não dependência.
- **Escopo de ambiente v1 (decisão pós-gate):** exportação plena = **Claude Code em Windows** (estações a empresa). **Cowork participa como receptor pleno** (o pacote é autossuficiente e funciona em qualquer Claude) e como **exportador em modo degradado** (sem transcripts locais → entrevista vira a fonte do histórico, declarado no dossiê; sem PowerShell → instruções passo a passo). O guia de distribuição documenta os dois cenários.
- **Pacote autossuficiente:** o zip carrega `CLAUDE.md` de assunção + `_handoff/` + **cópia da skill em `_handoff/skill/`** (auto-propagação). O receptor não precisa ter nada pré-instalado.
- **Fonte do histórico:** transcripts locais do Claude Code (`~/.claude/projects/<slug>/*.jsonl`), com **parâmetro de override `-TranscriptsPath`** (usado pela eval e por pastas movidas). Ausência ou falha de parse → degradação declarada para entrevista.
- **Segurança (bloqueante do gate v1 incorporado):** o scan de PII/segredos é o **ÚLTIMO passo antes da compactação e roda sobre a pasta de staging inteira** (`projeto/` + `_handoff/` + `CLAUDE.md` + `manifest.json`) — cobrindo o conteúdo GERADO pela skill (destilação, entrevista), não só o projeto de origem. A destilação **nunca transcreve valor literal de credencial**: substitui por `<credencial: obter com o dono/TI>` na lista de acessos. Exclusões estruturais na cópia (defesa em profundidade, antes de qualquer scan): `.env`, `.env.*`, `*.pem`, `*.pfx`, `*.p12`, `*.key`, `id_rsa*`, `credentials.json`, `secrets.*`, `local.settings.json`, `node_modules/`, `.venv/`, `venv/`, `__pycache__/`, `dist/`, `build/`, `.git/` (registrado no inventário que existia repositório), `dados/entrada/`, `dados/saida/`.
- **Zip portátil:** não usar `Compress-Archive` (PS 5.1 grava `\` e quebra extração no Linux/Cowork). Usar `[System.IO.Compression.ZipFile]` normalizando entradas para `/`; aviso para caminho relativo > 200 chars; validação pós-build: nenhuma entrada do zip contém `\`.

## Estrutura-alvo

```
skills/transferencia-projetos/
├── SKILL.md                        roteador dos dois modos + progressive disclosure
├── referencias/
│   ├── exportar.md                 fluxo: detecção → destilação → entrevista → montagem staging → scan PII (staging inteira) → zip
│   ├── assumir.md                  fluxo: validação do manifesto → leitura → apresentação → ambiente → próximo passo
│   ├── tipo-1-html.md              coletor HTML/software local (com e sem backend)
│   ├── tipo-2-rpa-python.md        coletor RPA/automações Python
│   ├── tipo-3-bi.md                coletor BI/dashboards
│   ├── tipo-4-excel.md             coletor Excel
│   ├── destilacao-historico.md     localizar JSONL (com -TranscriptsPath), destilar, degradar
│   └── checagem-pii.md             padrões, minimização, fluxo de decisão, ramo transcripts brutos
├── templates/
│   ├── CLAUDE-assuncao.md          CLAUDE.md que vai na raiz do pacote
│   ├── LEIA-ME-PRIMEIRO.md         manifesto humano+Claude
│   ├── manifest.schema.json        schema versionado (formato, tipo, autor, versão da skill e do Claude Code de origem, fonte do histórico)
│   └── dossie/                     contexto, estado-e-pendencias, regras-de-negocio,
│                                   historico-decisoes, como-rodar, inventario
└── scripts/
    ├── exportar-pacote.ps1         staging + exclusões estruturais + cópia da skill + zip portátil
    ├── checar-pii.ps1              scan sobre staging inteira; saída acionável (arquivo:linha:padrão)
    └── localizar-transcripts.ps1   resolve ~/.claude/projects do projeto; aceita -TranscriptsPath
```

## Fases e tarefas

### Fase 1 — Fundação

**Tarefa 1.1 — Esqueleto da skill**
- Agente: uma skill da equipe
- O que faz: SKILL.md com frontmatter Anthropic, roteamento exportar/assumir, gatilhos PT-BR, mapa de referências
- Evidência: frontmatter válido; nenhuma referência quebrada; gatilhos cobrem "transferir/exportar/passar projeto" e "assumir/receber/continuar projeto"
- Depende de: nenhuma

**Tarefa 1.2 — Templates do dossiê + manifest schema**
- Agente: uma skill da equipe
- O que faz: 6 templates de `_handoff/`, `LEIA-ME-PRIMEIRO.md`, `CLAUDE-assuncao.md`, `manifest.schema.json` com: versão do formato, tipo do projeto, data, autor, versão da skill, versão do Claude Code de origem, campo `fonte_do_historico` (transcripts | entrevista | mista)
- Evidência: templates completos, placeholders consistentes entre si e com o manifest
- Depende de: 1.1

**Tarefa 1.3 — Scripts PowerShell auxiliares**
- Agente: uma skill da equipe + uma skill da equipe (checar-pii)
- O que faz: os 3 scripts com cabeçalho de uso; exclusões estruturais completas (lista do Contexto técnico, incluindo `.env` e chaves); `-TranscriptsPath` no localizar-transcripts; zip via System.IO.Compression com `/` normalizado; dry-run
- Evidência: (a) dry-run em projeto de teste com `.env` e `id_rsa` plantados comprova que NÃO aparecem na lista de cópia; (b) zip gerado não contém nenhuma entrada com `\`; (c) `-TranscriptsPath` apontando para pasta arbitrária é respeitado
- Depende de: 1.2

### Fase 2 — Modo exportar

**Tarefa 2.1 — Fluxo de exportação + coletores por tipo + cópia da skill no pacote**
- Agente: uma skill da equipe
- O que faz: `exportar.md` (fluxo completo, incluindo montagem de staging e o passo explícito de copiar a própria skill para `_handoff/skill/` — localizando a pasta da skill no ambiente: `%USERPROFILE%\.claude\skills\` ou `skills/` do projeto) + os 4 coletores por tipo (HTML cobre com/sem backend)
- Evidência: cada coletor cobre os itens IN da spec para seu tipo; zip de teste contém `_handoff/skill/SKILL.md` íntegro
- Depende de: 1.3

**Tarefa 2.2 — Destilação de histórico**
- Agente: uma skill da equipe
- O que faz: `destilacao-historico.md` — localizar JSONL (com override), **calibrar o parser contra transcript real** (desta máquina, anonimizado) e não só sintético; extrair decisões/regras/pendências/tentativas descartadas; **regra: nunca transcrever valor literal de credencial** (substituir por `<credencial: obter com o dono/TI>`); degradação: parse falhou/formato irreconhecível → tratar como transcripts ausentes, declarar causa no dossiê e registrar versão de origem no manifest
- Evidência: transcript de teste nasce com **gabarito-de-plantas** (ex.: 4 decisões, 3 pendências, 2 tentativas descartadas, 1 credencial citada) → `historico-decisoes.md` contém N de N itens plantados, 0 inventados, e a credencial aparece APENAS como placeholder
- Depende de: 1.3

**Tarefa 2.3 — Checagem de PII e segredos (staging inteira) + ramo transcripts brutos**
- Agente: uma skill da equipe
- O que faz: `checagem-pii.md` + padrões do `checar-pii.ps1` (CPF, e-mail em massa, telefone, salário, chave de API/token, connection string, senha em texto); **alvo = pasta de staging completa** (projeto/ + _handoff/ + CLAUDE.md), último passo antes do zip; fluxo incluir/anonimizar/excluir com minimização por padrão; **ramo opcional transcripts brutos**: exportador pede → scan roda obrigatoriamente sobre os JSONL → recusa se houver segredo/credencial não anonimizado
- Evidência: scan detecta 100% dos padrões plantados **tanto em arquivos do projeto quanto em arquivos gerados em `_handoff/`**; transcript bruto com CPF plantado só entra anonimizado ou é bloqueado
- Depende de: 1.3

**Tarefa 2.4 — Entrevista mínima de exportação**
- Agente: uma skill da equipe
- O que faz: as ~5 perguntas-base + variações por tipo; mecanismo de apresentar a destilação ao exportador para confirmação/correção; fallback quando não há transcripts (entrevista vira fonte principal, `fonte_do_historico: entrevista` no manifest)
- Evidência: exportação de projeto de teste SEM transcripts gera dossiê com a marcação de fonte correta e as respostas incorporadas em `estado-e-pendencias.md` e `historico-decisoes.md`
- Depende de: 2.2

### Fase 3 — Modo assumir

**Tarefa 3.1 — Fluxo de assunção + CLAUDE.md do pacote**
- Agente: uma skill da equipe
- O que faz: `assumir.md` + `CLAUDE-assuncao.md`: validação do manifesto (inclusive presença de `_handoff/skill/`), ordem de leitura, apresentação obrigatória, verificação de ambiente, proposta de próximo passo; funciona sem a skill instalada no receptor
- Evidência: **checklist binário 5/5** na primeira resposta de um Claude em sessão limpa abrindo o pacote extraído: (1) resumo do projeto, (2) estado atual, (3) pendências, (4) resultado da verificação de ambiente, (5) proposta de próximo passo
- Depende de: 1.2, 2.1

### Fase 4 — Golden set + eval

**Tarefa 4.1 — Criar 5 projetos golden**
- Agente: uma skill da equipe (fan-out paralelo, 1 agente por golden)
- O que faz: `evals/goldens/{html-simples, html-backend, rpa-python, bi-dashboard, excel-controle}/`, cada um com: projeto sintético, pendências plantadas, transcript sintético **no formato JSONL calibrado pela 2.2**, versionado em `evals/goldens/<nome>/transcripts/`, gabarito com **≥ 10 perguntas** (≥ 2 respondíveis só pelo histórico) e **gabarito-de-plantas** (lista fechada do que foi plantado, incluindo segredos-pegadinha). Regras anti-contaminação: dados gerados do zero (nomes/CPFs/valores sintéticos, domínio `@exemplo.local`), **proibido ler projetos reais da máquina como base**; **≥ 2 goldens com segredo plantado DENTRO do transcript sintético** (prova o caminho destilação→dossiê); **`excel-controle` SEM transcripts** (prova a degradação para entrevista)
- Evidência: por golden: gabarito ≥ 10 perguntas + gabarito-de-plantas; `checar-pii.ps1` sobre o golden acha EXATAMENTE os itens do gabarito-de-plantas (achado fora da lista = contaminação, golden reprovado)
- Depende de: 2.1, 2.2, 2.3, 2.4

**Tarefa 4.2 — Runner de eval (protocolo fechado)**
- Agente: uma skill da equipe
- O que faz: `evals/` com roteiro reproduzível. Protocolo: (a) exportar cada golden passando `-TranscriptsPath evals/goldens/<nome>/transcripts/`; (b) validar zip (nenhuma entrada com `\`; `_handoff/skill/SKILL.md` presente); (c) extrair em diretório temporário FORA do repositório; (d) **sessão limpa = invocação headless do Claude (`claude -p`) com working directory na pasta extraída** — carrega apenas o CLAUDE.md do pacote, como um receptor real; (e) perguntas do gabarito aplicadas uma a uma; (f) **correção por LLM-judge com prompt fixo versionado em `evals/judge-prompt.md`** usando os critérios binários (fatos obrigatórios) de cada pergunta; (g) **smoke de retomada**: seguir literalmente o `como-rodar.md` e registrar PASSA/FALHA (HTML abre/renderiza; RPA executa dry-run; BI/Excel abre e a documentação referencia estruturas existentes); (h) verificação de segredos: nenhum item do gabarito-de-plantas aparece no pacote final; (i) registro em `evals/resultados/<data>.md`: modelo, data, ambiente, nome do pacote, % por golden, coluna retomada
- Evidência: runner executa ponta a ponta em 1 golden
- Depende de: 4.1, 3.1

**Tarefa 4.3 — Rodar a eval completa (verificação obrigatória da §1)**
- Agente: uma skill da equipe
- O que faz: os 5 goldens pelo protocolo da 4.2. Critérios de GO: **≥ 90% do gabarito por golden (≥ 9/10)**; retomada PASSA nos 5; **0 segredos do gabarito-de-plantas no pacote final**. Orçamento de iteração: até 2 ciclos corrigir→re-rodar inclusos
- Evidência: `evals/resultados/<data>.md` completo — **é a evidência exigida pela §1**
- Depende de: 4.2

### Fase 5 — Endurecimento e entrega

**Tarefa 5.1 — Review de segurança e qualidade**
- Agente: uma skill da equipe + uma skill da equipe
- O que faz: revisão adversarial dos scripts e instruções (PII, segredos, caminhos absolutos, falha silenciosa) **+ revisão dos dados dos 5 goldens** (confirmação de ficção: nenhum nome/CPF/valor real)
- Evidência: issues corrigidos ou aceitos com justificativa; declaração de ficção dos goldens registrada
- Depende de: 4.3

**Tarefa 5.2 — Guia de distribuição + documentação final**
- Agente: uma skill da equipe
- O que faz: guia com os dois cenários: (a) Claude Code Windows — copiar para `%USERPROFILE%\.claude\skills\`, passo a passo para leigo com captura do caminho; (b) **Cowork — receptor pleno via pacote autossuficiente e exportador degradado** (o que muda, o que declarar). Atualiza README e current-state
- Evidência: guia testável por leitor leigo; cenário Cowork documentado
- Depende de: 5.1

**Tarefa 5.3 — Marco: a área de governança (condição de distribuição)**
- Agente: dono do projeto (Luiz Castro) — fora do Claude
- O que faz: submeter à a área de governança (e TI, se aplicável) o pacote de evidências: relatório da eval (4.3), revisão de segurança (5.1), descrição do fluxo de PII/minimização. **Condiciona a publicação para toda a equipe na pasta compartilhada**; desenvolvimento e eval interna não dependem disso
- Evidência: registro do envio; aceite antes de distribuir
- Depende de: 5.1 (bloqueia apenas a distribuição, não o desenvolvimento)

## Estimativa (revista pós-gate)

| Fase | Tarefas | Estimativa |
|------|---------|------------|
| 1 — Fundação | 3 | 1 sessão |
| 2 — Exportar | 4 | 1,5 sessão |
| 3 — Assumir | 1 | 0,5 sessão |
| 4 — Golden set + eval | 3 | **3 sessões** (inclui até 2 ciclos de iteração da eval) |
| 5 — Endurecimento | 3 | 0,5 sessão + prazo externo do marco 5.3 |

## Riscos técnicos (revistos)

- **Segredo citado em conversa vaza via dossiê gerado** → scan sobre staging inteira como último passo + regra anti-transcrição de credencial na destilação + ≥2 goldens provando o caminho (bloqueante do gate v1, incorporado).
- **Formato JSONL real ≠ sintético** → parser calibrado com transcript real anonimizado; degradação declarada em falha de parse.
- **Zip Windows quebra no Linux** → System.IO.Compression com `/`; validação de entradas; Cowork como receptor testado pelo pacote autossuficiente.
- **Transcripts enormes** → destilar por sessão, incremental; N sessões mais recentes com corte declarado.
- **Golden contaminado com dado real** → geração do zero + gabarito-de-plantas com correspondência exata + revisão de ficção na 5.1.
- **Eval subjetiva** → LLM-judge com prompt versionado + critérios binários por pergunta + registro de modelo/ambiente/data.

## Revisões pós-gate v1

Incorporadas TODAS as correções do relatório `2026-08-03-gate-relatorio-v1.md`: bloqueante de PII sobre conteúdo gerado (Tarefas 2.2, 2.3, 4.1, 4.2); injeção de transcripts na eval (`-TranscriptsPath`, transcripts versionados); protocolo de grading fechado (LLM-judge, gabarito ≥10, registro de condições); prova de ficção do golden set; exclusões estruturais com `.env` e chaves; zip portátil; entrevista como tarefa própria (2.4) dependente da destilação; cópia da skill no pacote com evidência; ramo transcripts brutos; smoke de retomada; decisão de escopo v1 Cowork; golden sem transcripts; marco de a área de governança; Fase 4 reestimada com orçamento de iteração.

## Gate obrigatório

Este plano (v2) será re-submetido ao `o gate de revisão` antes de qualquer implementação.
