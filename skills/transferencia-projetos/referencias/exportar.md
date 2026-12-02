# Modo EXPORTAR — fluxo mestre

Objetivo: gerar `<nome-projeto>-transferencia-<AAAA-MM-DD>.zip`, um pacote **autossuficiente**: quem o receber abre o Claude na pasta extraída e o Claude reconstrói o contexto sozinho.

Execute os passos NA ORDEM. Não pule o passo 7 (scan) em hipótese alguma.

---

## Passo 0 — Situar

Confirme com o exportador em uma única rodada:
- A pasta do projeto é a pasta atual? (Se não, qual?)
- Quem vai receber (nome/área — vai no manifest, ajuda o receptor a se situar)?
- Há prazo/urgência (ex.: último dia da pessoa)? Se sim, priorize: o fluxo completo leva ~15-30 min de interação.

## Passo 1 — Detectar o tipo do projeto

Aplique a heurística sobre os arquivos da pasta (use Glob, ignore `node_modules/`, `.venv/`, `.git/`):

| Sinal (em ordem de verificação) | Tipo provável |
|---|---|
| `*.pbix` ou `*.pbit` presentes | **3 — BI/dashboard** |
| `*.py` presentes E (`requirements.txt` OU pasta `workflows/` OU menção a agendamento) | **2 — RPA/Python** |
| `*.html` presentes na raiz ou em `src/`/`public/` | **1 — HTML/software local** |
| Maioria dos arquivos úteis é `*.xlsx`/`*.xlsm` | **4 — Excel** |

Regras de desempate:
- HTML + Python juntos: se o Python serve o HTML (Flask/FastAPI/server), é **tipo 1 com backend**; se são independentes, pergunte qual é o projeto principal.
- BI + Excel juntos: `.pbix` ganha (Excel costuma ser fonte).
- Nada casou: tipo `outro` — siga o fluxo genérico (colete tudo que parecer fonte + regras via entrevista) e declare o tipo como `outro` no manifest.

**Sempre confirme com o exportador:** "Detectei que este é um projeto do tipo X (variante Y). Correto?" Só siga após confirmação. Então leia a referência `tipo-N-*.md` correspondente.

## Passo 2 — Destilar o histórico das conversas

Leia e siga [destilacao-historico.md](destilacao-historico.md). Resultado: rascunho de `historico-decisoes.md` + campo `fonte_do_historico` (transcripts | entrevista | mista).

**Ambiente sem transcripts locais (Cowork, máquina trocada, projeto do claude.ai):** siga direto para o Passo 3 — a entrevista vira a fonte principal e o manifest declara `fonte_do_historico: entrevista`.

## Passo 3 — Entrevista mínima (~5 perguntas + validação da destilação)

Duas partes, uma única interação se possível:

**(a) Validar a destilação** (se houve transcripts): apresente ao exportador a lista destilada de decisões/pendências/tentativas descartadas e pergunte: "Está correto? Falta algo? Algo aqui está errado ou desatualizado?" Incorpore correções — item corrigido substitui, item rejeitado sai.

**(b) Perguntas-base** (adapte à situação, acrescente as específicas do tipo vindas da referência `tipo-N`):
1. O que está **pendente ou pela metade** agora? O que você faria em seguida se não fosse sair?
2. Alguma **decisão ou regra de negócio importante que não está escrita** em lugar nenhum?
3. **Quem são as pessoas-chave** (quem pediu, quem valida, quem sabe do assunto, fornecedores internos de dado/acesso)?
4. Há **prazos, janelas ou eventos** que o receptor precisa saber (fechamento do período fiscal, entregas prometidas)?
5. Quais **acessos/credenciais** o receptor vai precisar obter e com quem (nunca colete os valores — só a lista)?

Se o exportador responder pouco (pressa), use o que veio e marque as lacunas no dossiê como "informação não disponível — exportação abreviada".

## Passo 4 — Coletar conforme o tipo

Siga a referência `tipo-N-*.md`: o que varrer, o que extrair de regras de negócio, o que documentar no `como-rodar.md`.

## Passo 5 — Montar a pasta de staging

Crie uma pasta de trabalho **fora do projeto** (ex.: `%TEMP%\transferencia-<nome>\` ou equivalente) com esta estrutura:

```
staging/
├── CLAUDE.md                     ← de templates/CLAUDE-assuncao.md, preenchido
├── manifest.json                 ← conforme templates/manifest.schema.json
├── _handoff/
│   ├── LEIA-ME-PRIMEIRO.md       ← de templates/LEIA-ME-PRIMEIRO.md, preenchido
│   ├── contexto.md               ← templates/dossie/, preenchidos com passos 1-4
│   ├── estado-e-pendencias.md
│   ├── regras-de-negocio.md
│   ├── historico-decisoes.md
│   ├── como-rodar.md
│   ├── inventario.md
│   └── skill/                    ← CÓPIA COMPLETA desta skill (auto-propagação)
└── projeto/                      ← cópia dos arquivos do projeto COM EXCLUSÕES
```

**Cópia da skill:** localize a pasta desta skill, nesta ordem — (1) `%USERPROFILE%\.claude\skills\transferencia-projetos\` no Windows ou `~/.claude/skills/transferencia-projetos/` no Linux/Cowork; (2) senão `skills/transferencia-projetos/` do projeto atual; (3) senão a pasta de onde esta referência foi lida — e copie-a inteira para `_handoff/skill/`. O zip DEVE conter `_handoff/skill/SKILL.md`.

**Exclusões estruturais na cópia do projeto** (nunca copiar, independente de scan):
`node_modules/`, `.venv/`, `venv/`, `__pycache__/`, `dist/`, `build/`, `.next/`, `.turbo/`, `coverage/`, `.git/` (anote no inventário que existia repositório git e onde fica o remoto), `dados/entrada/`, `dados/saida/`, `*.log`, `.env`, `.env.*` (exceto `.env.example`), `*.pem`, `*.pfx`, `*.p12`, `*.key`, `id_rsa*`, `credentials.json`, `secrets.*`, `local.settings.json`, `.claude/settings.local.json`.

Atalho Windows: `scripts/exportar-pacote.ps1 -ProjectPath <origem> -StagingPath <staging> -SkillPath <pasta-da-skill> -DryRun` (dry-run primeiro; revise a lista; depois sem `-DryRun`).
Sem script (Linux/Cowork): monte a staging com as ferramentas do ambiente aplicando as exclusões acima manualmente.

**Preencha o dossiê e o manifest** com o material dos passos 1-4. Regras:
- Nenhum caminho absoluto de máquina dentro do dossiê — use caminhos relativos à raiz do pacote.
- O que não se sabe: "informação não disponível", nunca inventado.
- Relatório de tamanho: se `projeto/` > 200 MB, mostre os maiores diretórios e pergunte o que pode ficar de fora (registrando no inventário o que ficou de fora e onde encontrar).

## Passo 6 — (Opcional) Transcripts brutos

**Só se o exportador pedir explicitamente.** Antes de copiar qualquer `.jsonl` para `_handoff/transcripts-brutos/`:
1. Rode o scan de PII/segredos sobre os JSONL (`scripts/checar-pii.ps1 -Path <pasta-jsonl>` ou varredura manual com os padrões de [checagem-pii.md](checagem-pii.md)).
2. Achou segredo/credencial: **recuse a inclusão** desses arquivos (ou anonimize criando cópia editada e re-rode o scan até limpar).
3. Achou PII: aplique o fluxo incluir/anonimizar/excluir com o exportador.
4. Registre `transcripts_brutos_incluidos: true` no manifest.

## Passo 7 — Scan final de PII/segredos (OBRIGATÓRIO, ÚLTIMO PASSO ANTES DO ZIP)

Leia e siga [checagem-pii.md](checagem-pii.md). O alvo é a **staging INTEIRA** — `projeto/`, `_handoff/` (inclusive o que você acabou de escrever), `CLAUDE.md`, `manifest.json`.

- Qualquer **segredo** encontrado (saída 2): remova/substitua por placeholder. Sem exceção — não existe pacote com segredo.
- Qualquer **PII** encontrada: fluxo incluir/anonimizar/excluir com o exportador; minimização por padrão.
- Re-rode o scan após cada correção, **até zerar os segredos**.
- **Arquivos declarados como não inspecionados** (binário, ou texto acima do limite de tamanho): o scan os lista em vez de ignorá-los. Binário em projeto de BI/Excel nunca vai zerar — **não fique em loop**: confira na ferramenta nativa e registre no manifest se foi conferido. Texto grande merece re-rodar com `-MaxFileSizeMB` maior, porque extração grande é onde PII mora. Ver a tabela de códigos de saída em [checagem-pii.md](checagem-pii.md).
- Registre o resultado no manifest (`pii.achados`, `pii.resolvidos`, e o que ficou sem inspeção).

## Passo 8 — Compactar (zip portátil) e validar

- Windows: **use `-SomenteZip`** —
  `scripts/exportar-pacote.ps1 -ProjectPath <origem> -StagingPath <staging> -ZipPath <destino>\<nome-projeto>-transferencia-<AAAA-MM-DD>.zip -SomenteZip`
  
  **Por que `-SomenteZip` é obrigatório aqui:** sem ele o script recopia `projeto/` da origem, e essa recópia **desfaz as correções de PII do passo 7** — o dado que você acabou de anonimizar volta para o pacote. Com `-SomenteZip` a staging é compactada como está. (Lição 02.)
  
  O script usa System.IO.Compression com entradas normalizadas para `/`. **Nunca use `Compress-Archive`** (PowerShell 5.1 grava `\` e o pacote quebra ao extrair no Linux).
- Linux/Cowork: `zip -r` (já usa `/`).
- Valide: (a) nenhuma entrada do zip contém `\`; (b) `_handoff/skill/SKILL.md` e `CLAUDE.md` presentes; (c) avise se algum caminho relativo > 200 caracteres.

## Passo 9 — Entregar

Informe ao exportador:
1. Caminho do zip gerado e tamanho.
2. Classificação: "Conteúdo interno{, com dados pessoais minimizados — trate com cuidado adicional}". Transporte por canal corporativo (SharePoint/Teams/e-mail interno).
3. Instrução de 1 linha para repassar ao receptor: *"Extraia o zip, abra o Claude (Code ou Cowork) na pasta extraída e diga: **assuma este projeto**."*
4. O que ficou de fora e por quê (segredos → lista de acessos; exclusões de tamanho).
