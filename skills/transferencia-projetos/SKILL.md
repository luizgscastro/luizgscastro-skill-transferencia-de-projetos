---
name: transferencia-projetos
description: >
  Transfere projetos entre pessoas sem perda de contexto, em duas fases. Use quando o usuário
  quiser TRANSFERIR, EXPORTAR ou PASSAR um projeto para outra pessoa (férias, desligamento,
  troca de responsável) — gera um pacote .zip autossuficiente com código, estado, pendências,
  regras de negócio e histórico destilado das conversas — ou quando quiser ASSUMIR, RECEBER ou
  CONTINUAR um projeto recebido de outra pessoa — reconstrói o contexto a partir do pacote.
  Gatilhos: "transferir projeto", "exportar projeto", "passar o projeto", "vou sair de férias",
  "vou sair da empresa", "empacotar projeto", "assumir projeto", "recebi um projeto",
  "continuar o projeto de", "pacote de transferência".
---

# Transferência de Projetos (projeto) — v1.0.0

Skill em duas fases para troca de responsável por um projeto sem perda de contexto.

## Qual modo usar

| O usuário quer... | Modo | Leia |
|---|---|---|
| Entregar/exportar/passar um projeto para outra pessoa | **EXPORTAR** | [referencias/exportar.md](referencias/exportar.md) |
| Receber/assumir/continuar um projeto de outra pessoa | **ASSUMIR** | [referencias/assumir.md](referencias/assumir.md) |

Se ambíguo, pergunte: "Você está **entregando** este projeto a alguém ou **recebendo** um projeto de alguém?"

## Mapa de referências (leia sob demanda, não tudo de uma vez)

| Arquivo | Quando ler |
|---|---|
| `referencias/exportar.md` | Sempre, no modo exportar — é o fluxo mestre |
| `referencias/assumir.md` | Sempre, no modo assumir |
| `referencias/tipo-1-html.md` | Projeto detectado como HTML/software local |
| `referencias/tipo-2-rpa-python.md` | Projeto detectado como RPA/automação Python |
| `referencias/tipo-3-bi.md` | Projeto detectado como BI/dashboard |
| `referencias/tipo-4-excel.md` | Projeto detectado como Excel |
| `referencias/destilacao-historico.md` | No passo de destilação do histórico (exportar) |
| `referencias/checagem-pii.md` | No passo de checagem de PII/segredos (exportar) |
| `templates/` | Modelos do dossiê, CLAUDE.md do pacote e manifest — copie e preencha |
| `scripts/` | Atalhos PowerShell (Windows). Sem eles, siga as instruções manuais das referências |

## Regras invioláveis (valem nos dois modos)

1. **Segredos nunca viajam no pacote.** `.env`, chaves, senhas, tokens: são excluídos estruturalmente na cópia E varridos no scan final. Viram lista "acessos a obter" no `como-rodar.md`. Não existe opção de incluir.
2. **O scan de PII/segredos é o ÚLTIMO passo antes de compactar e roda sobre a pasta de staging INTEIRA** (`projeto/` + `_handoff/` + `CLAUDE.md` + `manifest.json`) — inclusive sobre o conteúdo que esta skill gerou (destilação, entrevista).
3. **Minimização por padrão** (LGPD/política interna de privacidade): identificador interno em vez de CPF, iniciais em vez de nome completo. Dado pessoal só entra no pacote com decisão explícita do exportador, registrada no manifest.
4. **Nunca transcreva valor literal de credencial** citada em conversa ou arquivo — substitua por `<credencial: obter com o dono/TI>`.
5. **Honestidade sobre lacunas:** o que não foi capturado é declarado como "informação não disponível" no dossiê — nunca omitido nem inventado.
6. **Sem privilégio de admin:** nenhuma instrução gerada pode exigir instalação com privilégio de administrador; oriente chamado no service desk quando aplicável (política de segurança da informação).

## Ambientes suportados (v1)

- **Claude Code no Windows (estações a empresa):** fluxo completo, com scripts.
- **Cowork / VM Linux:** assunção plena (o pacote é autossuficiente). Exportação em modo degradado: sem transcripts locais (a entrevista vira a fonte do histórico, declarado no manifest) e sem scripts PowerShell (siga as alternativas manuais de cada referência).
