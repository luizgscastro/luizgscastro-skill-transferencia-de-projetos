# Skill de Transferência de Projetos

Uma skill do Claude Code que resolve um problema específico: **projetos desenvolvidos com IA ficam presos à pessoa que os começou.**

Quando alguém sai de férias, deixa a empresa ou passa o bastão, quem assume recebe uma pasta de arquivos sem contexto — não sabe o que o projeto faz, até onde caminhou, nem o que está pendente. E o histórico das conversas com o assistente, onde moram as decisões e o *porquê* de cada escolha, não acompanha os arquivos. O desenvolvimento trava ou recomeça do zero.

A skill funciona em duas fases:

**Exportar** — quem entrega abre o Claude Code na pasta do projeto e diz *"transferir este projeto"*. A skill detecta o tipo, lê os transcripts locais das conversas e destila decisões, regras e tentativas descartadas, faz ~5 perguntas sobre o que os arquivos não contam, varre o projeto, checa dados pessoais e segredos, e gera um `.zip`.

**Assumir** — quem recebe extrai, abre o Claude na pasta e diz *"assuma este projeto"*. **Não precisa instalar nada:** o pacote carrega um `CLAUDE.md` que faz qualquer Claude se apresentar com resumo, estado, pendências, verificação de ambiente e próximo passo.

Tipos suportados: HTML/software local (com e sem backend), RPA e automações Python, BI/dashboards, e Excel.

---

## O que há de interessante aqui

Além da skill em si, o repositório preserva **como ela foi construída e verificada** — que é a parte mais reaproveitável.

### A verificação encontrou quatro defeitos de segurança reais

A suíte de avaliação não serviu para carimbar a skill; ela a consertou. Os três primeiros defeitos são da mesma família — **um controle de segurança que reporta sucesso que não conquistou**:

| Defeito | Como se manifestava |
|---|---|
| [Regex com `\b` não casava `PREFIXO_PASSWORD=`](docs/lessons-learned/01-regex-boundary-nao-casa-prefixo-underscore.md) | `\b` não gera fronteira depois de `_`, então a convenção mais comum de `.env` passava batido |
| [Compactar desfazia a anonimização](docs/lessons-learned/02-recopia-da-origem-desfaz-anonimizacao.md) | o script recopiava a origem ao gerar o zip, reintroduzindo o dado que acabara de ser removido — em silêncio, segundos depois do scan dizer "limpo" |
| [Scan pulava arquivo sem avisar](docs/lessons-learned/03-scan-que-pula-arquivo-em-silencio.md) | arquivos acima de 20 MB eram descartados por um `Where-Object` e nunca contados; um CSV de 24 MB com mil CPFs passaria como "LIMPO" |
| Cópia que falhava sem alarme | `Copy-Item` sem `-ErrorAction Stop` produzia pacote incompleto — e arquivo travado no Excel é o caso *normal* de quem entrega às pressas |

A lição transversal está documentada: **ao achar um defeito dessa família, procure os irmãos dele imediatamente.** Os três scripts foram escritos na mesma sessão, com a mesma cabeça, e repetiam o mesmo descuido.

### Como foi verificada

Forma de verificação: **5 projetos golden**, um por tipo suportado. Cada um exportado e depois assumido por um Claude cego — que só enxerga o pacote, nunca o projeto original — e corrigido por um terceiro agente contra um gabarito fechado.

| Métrica | Resultado |
|---|---|
| Goldens aprovados | **5 de 5** |
| Perguntas de contexto respondidas | **83 de 84 (98,8%)** |
| Perguntas respondíveis **só** pelo histórico destilado | **24 de 24** |
| Smoke de retomada (executar o projeto seguindo só a documentação do pacote) | **5 de 5 PASSA** |
| Segredos vazados | **0** |

Os smokes foram executados de verdade: página aberta no navegador com DOM real, servidor Flask no ar, `--dry-run` batendo byte a byte, planilha recalculada no Excel via COM.

Para reproduzir: `pwsh -File evals/preparar-goldens.ps1` (gera o `.env` de um golden, que não é versionado de propósito) e depois `pwsh -File evals/runner.ps1 -Etapa preparar`. O protocolo está em [`evals/PROTOCOLO.md`](evals/PROTOCOLO.md).

O resultado completo, **com as ressalvas honestas da rodada**, está em [`evals/resultados/`](evals/resultados/). Uma delas: o único erro registrado é defeito do *gabarito*, não do pacote — e foi deixado como medido, em vez de reescrever a pergunta para subir o número.

### O ciclo de desenvolvimento

[`docs/engenharia/`](docs/engenharia/) tem a spec, o plano e **os dois relatórios do gate adversarial**. O primeiro plano levou **NO-GO**: um red-team de 6 agentes encontrou um bloqueante de segurança — o scan de PII varria o projeto de origem, mas não o conteúdo que a própria skill *gerava*, e é na conversa destilada que uma credencial citada em texto livre tem mais chance de aparecer. O plano foi reescrito e só então aprovado.

---

## Estrutura

```
skills/transferencia-projetos/   a skill
├── SKILL.md                     roteador dos dois modos
├── referencias/                  fluxos (exportar, assumir), 4 coletores por tipo,
│                                 destilação de histórico, checagem de PII
├── templates/                    CLAUDE.md de assunção, manifesto, 6 arquivos do dossiê
└── scripts/                      varredura, checagem de PII, empacotamento portátil

evals/                            a verificação
├── goldens/                      5 projetos de teste, com gabarito e armadilhas plantadas
├── judge-prompt.md               régua do corretor
├── runner.ps1                    etapas determinísticas
├── PROTOCOLO.md                  protocolo e limitações declaradas
└── resultados/                   evidência por rodada

docs/
├── lessons-learned/              as 4 lições, com sintoma → causa-raiz → correção
├── engenharia/                   spec, plano e relatórios do gate
├── prompts/                      variantes para projetos nascidos no chat
└── GUIA-DE-USO.md                instalação e uso, para quem não é técnico
```

---

## Instalar

Copie `skills/transferencia-projetos/` para a pasta de skills do seu perfil:

- **Windows:** `%USERPROFILE%\.claude\skills\transferencia-projetos\`
- **Linux/macOS:** `~/.claude/skills/transferencia-projetos/`

Não exige privilégio de administrador. Para **assumir** um projeto recebido, não é preciso instalar nada.

O [guia de uso](docs/GUIA-DE-USO.md) tem o passo a passo completo.

---

## Decisões de projeto que valem explicação

**Segredos nunca viajam no pacote.** Dupla barreira: exclusão estrutural na cópia (`.env`, `*.key`, `*.pem` e outros nunca são copiados) e varredura sobre o pacote montado. Em vez dos valores, o pacote leva uma lista "qual credencial obter e com quem".

**A varredura roda por último, sobre o pacote inteiro.** Inclusive sobre o conteúdo que a própria skill gerou. Foi o bloqueante do primeiro gate: o vetor mais provável de vazamento não é um arquivo do projeto, é uma credencial citada numa conversa e transcrita para o dossiê.

**O pacote é autossuficiente.** Quem recebe não instala nada — decisão tomada para eliminar atrito justamente de quem tem menos familiaridade técnica.

**Transcripts brutos não entram.** São enormes, instáveis e cheios de dado pessoal. Eles são *fonte* da destilação, não conteúdo do pacote.

**Lacuna declarada vale mais que texto bonito.** Tudo que não foi capturado é registrado como "informação não disponível" — quem assume toma decisão em cima do que estiver escrito.

---

## Limitações conhecidas

- **Conversas fora do Claude Code** (navegador, chat) não têm arquivo local para ler. O histórico vem então da entrevista, e o pacote declara isso para o receptor calibrar a confiança. Há [prompts específicos](docs/prompts/) para esse caso.
- **Arquivos binários** (`.xlsx`, `.pbix`) não são inspecionados pela varredura. São declarados como não inspecionados, com instrução de conferência manual.
- **Os scripts são PowerShell.** Em outros ambientes a skill degrada para instruções passo a passo — o conteúdo é o SKILL.md, os scripts são atalho.
- A eval roda com subagentes isolados, não com processos separados. A limitação e o protocolo pleno estão em [`evals/PROTOCOLO.md`](evals/PROTOCOLO.md).

---

## Licença

MIT — veja [LICENSE](LICENSE).

Os projetos em `evals/goldens/` são **sintéticos**: nomes, e-mails, CPFs e valores são fictícios, criados para a suíte de testes.
