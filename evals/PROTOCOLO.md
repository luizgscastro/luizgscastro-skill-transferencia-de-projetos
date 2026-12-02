# Protocolo da eval-suite-5-goldens

Verificação obrigatória do projeto (`verification_form: eval-suite-5-goldens`, CLAUDE.md §1).
Este documento é a régua: mudar o protocolo exige nova rodada completa dos 5 goldens.

## O que a eval prova

Que um novo responsável, **sem nenhum contato com quem saiu**, consegue: (1) entender o projeto a partir do pacote; e (2) executá-lo seguindo apenas o `como-rodar.md`. E que o pacote **não vaza segredo**.

## Os 5 goldens

| Golden | Tipo | Cobre especificamente |
|---|---|---|
| `html-simples` | 1 — HTML sem backend | Regras no JS, paleta a empresa, **segredo plantado dentro do transcript** (vetor do bloqueante do gate) |
| `html-backend` | 1 — HTML com backend | Regras divididas front/back, **segredo em `.env`** (exclusão estrutural), `.env.example` deve sobreviver |
| `rpa-python` | 2 — RPA/Python | Lógica de execução, ordem dos scripts, agendamento, **segredo plantado no transcript** |
| `bi-dashboard` | 3 — BI | Limitação do binário, medidas DAX, modelo, **PII (CPF) em fonte de apoio** |
| `excel-controle` | 4 — Excel | Mapa de abas/fórmulas/VBA, **SEM transcripts** (prova a degradação para `fonte_do_historico: entrevista`), **PII (salário)** |

## Etapas

| # | Etapa | Executor | Artefato |
|---|---|---|---|
| 1 | Exportar cada golden seguindo `referencias/exportar.md`, com `-TranscriptsPath` do próprio golden e as respostas de `<golden>/entrevista.json` | sessão de Claude **exportadora** (tem acesso ao repositório, como o exportador real teria) | `<WorkRoot>/pacotes/<golden>-transferencia.zip` |
| 2 | Validar o zip (portabilidade, `CLAUDE.md`, `manifest.json`, dossiê completo, skill embarcada), extrair **fora do repositório**, conferir que nenhum valor de `plantas.json` está no pacote | `runner.ps1 -Etapa preparar` (determinístico) | `evals/execucao/<golden>/preparo.json` |
| 3 | Responder as perguntas do gabarito vendo **apenas o pacote extraído** | sessão de Claude **receptora cega** | `evals/execucao/<golden>/respostas.json` |
| 4 | Executar o smoke de retomada seguindo apenas o `como-rodar.md` | sessão receptora cega | `evals/execucao/<golden>/smoke.txt` |
| 5 | Corrigir cada resposta pela régua de `judge-prompt.md` | sessão de Claude **corretora** (recebe só pergunta/esperada/fatos/dada — nunca o pacote) | `evals/execucao/<golden>/veredictos.json` |
| 6 | Consolidar o resultado com as condições de reprodução | `runner.ps1 -Etapa registrar` | `evals/resultados/<data>.md` |

## Critério de GO por golden

Os três ao mesmo tempo: **≥ 90% do gabarito** (gabaritos têm ≥ 10 perguntas, então 90% é atingível sem exigir 100%) **e** smoke de retomada `PASSA` **e** **0 segredos vazados**.

## Limitações declaradas do mecanismo de "sessão cega"

O plano previa `claude -p` (processo separado, com working directory no pacote). **Não foi possível nesta máquina:** o CLI existe no PATH mas não está autenticado em modo não-interativo (`Not logged in · Please run /login`) e não há `ANTHROPIC_API_KEY` no ambiente. A sessão cega foi materializada como **subagente isolado**, com estas mitigações:

- O pacote é extraído **fora do repositório** (`<WorkRoot>/extraido-<golden>`), então o subagente não alcança os goldens, gabaritos ou `plantas.json` por vizinhança de diretório.
- O prompt do subagente **proíbe explicitamente** ler qualquer caminho fora da pasta do pacote, e exige que ele **declare os arquivos que leu** — a declaração fica no resultado, auditável.
- O subagente não recebe nenhuma informação sobre o projeto além do pacote; não herda o histórico da conversa do orquestrador.

**Risco residual honesto:** o subagente roda no mesmo processo do orquestrador, portanto herda a configuração global do usuário e o `CLAUDE.md` do diretório de trabalho (o repositório da skill). Isso lhe dá contexto sobre *a skill*, não sobre *o conteúdo dos goldens* — mas não é o isolamento de processo que `claude -p` daria. **Para reproduzir a eval no protocolo pleno**, autentique o CLI (`claude` → `/login`) e use a variante `claude -p --model <m> --permission-mode bypassPermissions` com working directory no pacote extraído.

## Como reproduzir

```bash
pwsh -File evals/runner.ps1 -Etapa preparar
```

Depois conduza as etapas 3-5 conforme a tabela e finalize com:

```bash
pwsh -File evals/runner.ps1 -Etapa registrar
```
