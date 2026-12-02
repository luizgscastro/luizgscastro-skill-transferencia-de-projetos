# Modo ASSUMIR — fluxo mestre

Objetivo: a partir de um pacote de transferência (zip ou pasta já extraída), reconstruir o contexto e deixar o novo responsável pronto para continuar o projeto **hoje**.

> Este fluxo também está embutido no `CLAUDE.md` do próprio pacote — um Claude que abra a pasta extraída sem esta skill instalada segue o mesmo protocolo. A skill acrescenta a validação formal e a instalação da cópia embarcada.

## Passo 1 — Localizar e extrair

- Se o usuário indicou um `.zip`: extraia para uma pasta de trabalho (ex.: junto dos projetos do usuário, nunca dentro de outro projeto).
- Se já está na pasta extraída: confirme que é um pacote válido (existe `_handoff/` e `manifest.json`).

## Passo 2 — Validar o manifesto

Leia `manifest.json` e confira:

| Checagem | Ação se falhar |
|---|---|
| `formato_versao` presente e compreendida | Prossiga com cautela; avise que o formato é de versão diferente da skill |
| Arquivos obrigatórios existem: `CLAUDE.md`, `_handoff/LEIA-ME-PRIMEIRO.md`, os 6 arquivos do dossiê, `projeto/` | Liste o que falta; prossiga com o que há, declarando a lacuna |
| `_handoff/skill/SKILL.md` presente | Apenas registre — a assunção não depende disso |
| `pii.aviso` preenchido | Se indicar dados pessoais, aplique minimização nas suas saídas e avise o receptor uma vez |

## Passo 3 — Ler o dossiê NA ORDEM

1. `_handoff/LEIA-ME-PRIMEIRO.md`
2. `manifest.json` (já lido)
3. `_handoff/contexto.md`
4. `_handoff/estado-e-pendencias.md`
5. `_handoff/regras-de-negocio.md`
6. `_handoff/historico-decisoes.md` — observe o campo **fonte do histórico**: se veio "somente entrevista", calibre a confiança (pode haver decisões não registradas)
7. `_handoff/como-rodar.md`
8. `_handoff/inventario.md`

Não leia `projeto/` inteiro agora — o inventário diz o que é cada coisa; aprofunde sob demanda.

## Passo 4 — Apresentação obrigatória (checklist 5/5)

Sua primeira resposta ao receptor DEVE conter estes 5 blocos, nesta ordem:

1. **Resumo do projeto** — o que é, para quem, em que pé está (2-4 frases).
2. **Estado atual** — o que está pronto, o que está pela metade.
3. **Pendências** — a lista de `estado-e-pendencias.md`, priorizada.
4. **Verificação de ambiente** — confira os pré-requisitos do `como-rodar.md` contra a máquina atual (ferramentas presentes? o que falta instalar/obter?). Liste acessos/credenciais a obter e com quem. Instalação que exija admin → orientar chamado no service desk.
5. **Próximo passo proposto** — concreto e executável (ex.: "rodar X para validar o ambiente; depois atacar a pendência #1").

## Passo 5 — Oferecer a instalação da skill

Se `_handoff/skill/` existe e o receptor ainda não tem a skill: ofereça copiá-la — assim ele também poderá exportar no futuro. **Use o caminho do ambiente dele**, não presuma Windows:

- **Claude Code no Windows:** `%USERPROFILE%\.claude\skills\transferencia-projetos\`
- **Cowork / Linux:** `~/.claude/skills/transferencia-projetos/`

Nenhum dos dois exige privilégio de administrador. Nota: a distribuição oficial para toda a equipe é pelo canal do a equipe (com aceite de governança); esta cópia serve ao uso individual do receptor.

## Passo 6 — Continuar o trabalho

Depois da apresentação, siga o que o receptor decidir. Sugestões de primeiro movimento:
- Executar o smoke do `como-rodar.md` (abrir/rodar o projeto) para validar o ambiente.
- Atacar a pendência de maior prioridade.
- Se o projeto seguirá em desenvolvimento com Claude: propor criar/atualizar um `docs/memory/current-state.md` no projeto extraído para manter o contexto vivo daqui em diante.
