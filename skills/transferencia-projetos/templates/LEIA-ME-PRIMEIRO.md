# LEIA-ME PRIMEIRO — Pacote de transferência: {{NOME_PROJETO}}

> **Para o novo responsável (humano):** você recebeu este projeto de {{EXPORTADOR}}.
> Para assumir com contexto completo, você só precisa de 3 passos:
>
> 1. Extraia este zip para uma pasta sua (se ainda não extraiu).
> 2. Abra o **Claude** (Claude Code ou Cowork) nesta pasta.
> 3. Diga: **"assuma este projeto"**.
>
> O Claude vai ler este pacote e te apresentar: o que o projeto é, onde parou, o que está pendente e qual o próximo passo. Sem precisar perguntar nada a quem saiu.

## O que há neste pacote

| Item | O que é |
|---|---|
| `CLAUDE.md` | Instruções que fazem o Claude entrar em modo de assunção automaticamente |
| `manifest.json` | Ficha técnica do pacote (tipo, data, autor, fonte do histórico, checagem de PII) |
| `_handoff/contexto.md` | O que é o projeto, por que existe, para quem |
| `_handoff/estado-e-pendencias.md` | Onde parou e o que falta |
| `_handoff/regras-de-negocio.md` | As regras que o código/planilha não conta sozinho |
| `_handoff/historico-decisoes.md` | Decisões tomadas e por quê — destilado das conversas com o Claude |
| `_handoff/como-rodar.md` | Pré-requisitos, passo a passo de execução e **acessos que você precisa obter** |
| `_handoff/inventario.md` | O que é cada arquivo relevante de `projeto/` |
| `_handoff/skill/` | Cópia da skill de transferência — para você também poder exportar projetos no futuro |
| `projeto/` | Os arquivos do projeto, íntegros |

## Ficha rápida

- **Projeto:** {{NOME_PROJETO}} — tipo {{TIPO_PROJETO}}
- **Exportado por:** {{EXPORTADOR}} em {{DATA_GERACAO}}
- **Destinatário previsto:** {{DESTINATARIO}}
- **Fonte do histórico:** {{FONTE_HISTORICO}}
- **Dados pessoais:** {{AVISO_PII}}

## Avisos importantes

- **Credenciais não viajam no pacote.** A lista do que obter (e com quem) está em `_handoff/como-rodar.md`.
- **Classificação:** conteúdo interno. Não repasse fora dos canais corporativos.
- **Quer instalar a skill** (para você também poder exportar projetos)? Copie `_handoff/skill/` para:
  - **Windows (Claude Code):** `%USERPROFILE%\.claude\skills\transferencia-projetos\`
  - **Cowork / Linux:** `~/.claude/skills/transferencia-projetos/`
  
  Não exige privilégio de administrador — é uma pasta no seu próprio perfil. Redistribuição ampla na a empresa segue o canal oficial do a equipe (avaliação de a área de governança).
