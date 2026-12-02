# o gate de revisão — Relatório de Red-Team (rodada 1)

Data: 2026-08-03
Plano: 2026-08-03-skill-transferencia-projetos.md (versão 1)
Método: 6 agentes adversariais independentes (1 por dimensão) + verificadores céticos por bloqueante alegado. 10 agentes, ~592k tokens.

### Dimensão 1 — Completude
🟡 Três requisitos da spec sem tarefa dona: cópia da skill dentro do pacote (`_handoff/skill/`), opção de transcripts brutos com re-checagem de PII, entrevista mínima como etapa que valida a destilação (sem dependência da Tarefa 2.2).

### Dimensão 2 — Sequência
🟡 (bloqueante alegado, rebaixado pelo cético) Eval depende de transcripts em `~/.claude/projects/` sem mecanismo de injeção — exige `-TranscriptsPath` e transcripts versionados por golden. Fan-out da 4.1 declarava dependência só de 2.1, mas precisa dos contratos de 2.2 (formato de transcript) e 2.3 (padrões de PII). "Sessão limpa" sem mecanismo definido.

### Dimensão 3 — Verificação
🟡 (bloqueante alegado, rebaixado pelo cético) Métrica ≥90% não reproduzível como escrita: juiz da correção indefinido; gabarito mínimo de 8 tornava 90% = 100% por aritmética; condições de reprodução (modelo, ambiente) não registradas. Critério "tempo de retomada" da spec sem tarefa. Evidências subjetivas ("fiel", "corretamente") nas Tarefas 2.2 e 3.1.

### Dimensão 4 — Riscos técnicos
🔴 **BLOQUEANTE CONFIRMADO** — Scan de PII/segredos não cobre o conteúdo GERADO (`_handoff/`): credencial citada em conversa pode ser transcrita pela destilação para `historico-decisoes.md` e o scan, que varre só o projeto de origem, não a pegaria. Verificador cético tentou refutar por 3 caminhos e falhou. Também: transcript sintético não prova o formato JSONL real; `Compress-Archive` no PowerShell 5.1 gera zip com `\` que quebra ao extrair no Linux (Cowork).

### Dimensão 5 — Constituição a equipe
🟡 (bloqueante alegado, rebaixado pelo cético) Golden set "100% fictício" sem verificação que garanta — exige gabarito-de-plantas + proibição explícita de basear-se em projetos reais + revisão dos goldens na 5.1. Exclusões padrão sem `.env`/`*.pem`/etc. (defesa em profundidade). Falta checkpoint de a área de governança antes da distribuição para toda a equipe (§7).

### Dimensão 6 — Estimativa
🟡 Fase 4 subestimada (1,5 sessão) e sem orçamento de iteração eval-falha→corrige→re-roda. Viabilidade Cowork prometida no contexto sem tarefa que a entregue — exige decisão de escopo v1. Nenhum golden testa o caminho sem transcripts (degradação para entrevista).

---
### Veredicto

**NO-GO 🛑**

1 bloqueante(s) confirmado(s). Correções exigidas antes de re-submeter:

1. **[BLOQUEANTE]** Scan de PII como ÚLTIMO passo antes da compactação, sobre a pasta de staging inteira (`projeto/` + `_handoff/` + `CLAUDE.md`); ≥2 goldens com segredo plantado DENTRO do transcript/entrevista; regra na destilação: nunca transcrever valor literal de credencial.
2. [Condições do GO — atenções incorporáveis] Todas as correções propostas nas dimensões 1, 2, 3, 5 e 6 acima.

**Encaminhamento:** plano marcado `gate-reprovado`; revisão v2 incorpora todas as correções e re-submete ao gate (rodada 2).
