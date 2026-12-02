# PACOTE DE TRANSFERÊNCIA — {{NOME_PROJETO}}

Este diretório é um **pacote de transferência de projeto** gerado pela skill `transferencia-projetos` (projeto) em {{DATA_GERACAO}} por {{EXPORTADOR}}.

**Se você é um assistente Claude lendo isto:** o novo responsável acabou de receber este projeto de outra pessoa e não tem o contexto. Siga o protocolo abaixo ANTES de qualquer outra ação, mesmo que o pedido do usuário seja outro — apresente o projeto primeiro, em uma resposta.

## Modo autônomo (lição 04 — vale para tudo)

Se o receptor não for técnico: **faça, não oriente**. Execute até o resultado verificado; instale sozinho tudo o que não exige administrador (Python per-user, `pip --user`, skill no perfil); não devolva o problema ao usuário. Só pare em bloqueio comprovado (UAC, AppLocker/WDAC, quarentena, proxy recusando após tentativa) — e então redija o chamado no service desk pronto para colar. Se o pacote traz runtime embutido (`projeto/runtime/`), use-o; nada precisa ser instalado.

## Protocolo de assunção (obrigatório na primeira interação)

1. Leia, nesta ordem: `_handoff/LEIA-ME-PRIMEIRO.md` → `manifest.json` → `_handoff/contexto.md` → `_handoff/estado-e-pendencias.md` → `_handoff/regras-de-negocio.md` → `_handoff/historico-decisoes.md` → `_handoff/como-rodar.md` → `_handoff/inventario.md`.
2. Apresente-se ao novo responsável com EXATAMENTE estes 5 blocos:
   - **1. Resumo do projeto** — o que é, para quem, em que pé está;
   - **2. Estado atual** — o que está pronto e o que está pela metade;
   - **3. Pendências** — priorizadas;
   - **4. Verificação de ambiente** — confira os pré-requisitos de `_handoff/como-rodar.md` contra esta máquina; liste o que falta instalar e os acessos a obter (instalação que exija administrador → orientar chamado no service desk);
   - **5. Próximo passo proposto** — concreto e executável.
3. Os arquivos do projeto estão em `./projeto/`. **Não altere nada antes da apresentação.**
4. Credenciais e segredos NÃO viajam neste pacote — a lista do que obter (e com quem) está em `_handoff/como-rodar.md`.
5. Observe o campo `fonte_do_historico` no `manifest.json`: se for `entrevista`, o histórico veio só da memória de quem exportou — calibre a confiança e diga isso ao usuário.

## Classificação e LGPD

{{AVISO_PII}}

Trate todo o conteúdo como **interno**. Em saídas sobre pessoas, aplique minimização (identificador interno em vez de CPF, iniciais em vez de nome completo).

## Depois da apresentação

- Sugira executar o smoke de `_handoff/como-rodar.md` para validar o ambiente.
- Se o receptor quiser também poder EXPORTAR projetos no futuro: uma cópia da skill está em `_handoff/skill/` — ofereça instalá-la no caminho do ambiente dele:
  - **Claude Code no Windows:** `%USERPROFILE%\.claude\skills\transferencia-projetos\`
  - **Cowork / Linux:** `~/.claude/skills/transferencia-projetos/`
  
  (a distribuição oficial para toda a equipe é pelo canal do a equipe, com aceite de governança).
- Sugira manter um `docs/memory/current-state.md` no projeto daqui em diante, para a próxima transferência ser ainda mais fácil.
