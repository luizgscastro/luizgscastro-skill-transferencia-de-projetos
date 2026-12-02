# Prompt — exportar projeto nascido no chat do Claude

**Para quem:** pessoa que desenvolveu um projeto conversando com o Claude no navegador (claude.ai), sem Claude Code e sem Cowork. Caso típico: artefato alimentado por planilha.

**Por quê:** a skill `transferencia-projetos` precisa de pasta local e dos transcripts do Claude Code. No chat não existe nenhum dos dois — mas o Claude **daquela conversa** tem o histórico inteiro vivo no contexto, o que torna a destilação até mais fiel do que ler transcripts. Este roteiro usa isso.

**Equivalência com a skill:** cobre as mesmas etapas da fase de exportação (entrevista → coleta por tipo → dossiê → checagem de PII → empacotamento), com os coletores **tipo 1 (HTML)** e **tipo 4 (Excel)** combinados, que é o que um artefato com planilha exige.

---

## Como usar

1. Envie para a pessoa o bloco da seção seguinte, junto da mensagem de acompanhamento.
2. Ela **cola o bloco na conversa onde o projeto foi feito** — não numa conversa nova, senão o histórico se perde. É o ponto crítico.
3. O Claude dela conduz: pergunta, gera os documentos, orienta o empacotamento.

---

## O bloco para ela colar

Você vai me ajudar a transferir este projeto para o a equipe (a equipe) da a empresa, que vai dar seguimento e colocá-lo no padrão da área.

Quem vai assumir não participou de nenhuma conversa nossa e não sabe nada sobre este projeto. Tudo que você e eu decidimos aqui, e o porquê de cada escolha, só existe nesta conversa — se não for registrado agora, se perde.

Sua tarefa tem 4 partes. Faça uma de cada vez, nesta ordem, e espere minha resposta antes de seguir para a próxima.

Três regras que valem para tudo o que você vai escrever:

- **Linguagem de negócio, não técnica.** Quem vai ler precisa entender o projeto, não decifrar código.
- **Nunca invente.** O que você não souber, escreva "informação não disponível" e siga. Lacuna declarada vale mais que texto bonito e errado.
- **Nunca escreva senha, chave de acesso ou token** em nenhum documento, mesmo que eu tenha colado algum aqui na conversa. Escreva `<credencial: obter com o dono>` e registre na lista de acessos.

### PARTE 1 — Me pergunte o que só eu sei

Antes de escrever qualquer documento, me faça estas perguntas, todas de uma vez e numeradas, para eu responder de uma vez só:

1. O que ficou **pendente ou pela metade**? O que você faria a seguir se continuasse neste projeto?
2. Existe alguma **regra ou combinação que não está escrita** em lugar nenhum — algo que ficou só no verbal com alguém?
3. **Quem são as pessoas-chave**: quem pediu, quem usa, quem valida, quem fornece os dados?
4. Há **prazo, data ou evento** que o a equipe precisa saber (fechamento mensal, entrega prometida, reunião)?
5. **De onde vem a planilha**: alguém preenche à mão, é exportada de algum sistema, ou chega por e-mail? Com que frequência é atualizada? Alguém mais usa essa mesma planilha para outra coisa?
6. A planilha contém **dado pessoal** (nome, matrícula, CPF, salário, telefone) ou **dado confidencial** (cliente, contrato, proposta, preço)?
7. O que **já deu errado** alguma vez — algum resultado que saiu estranho, alguma coisa que quebrou, algum caso que você precisou corrigir à mão?

Depois que eu responder, siga para a Parte 2.

### PARTE 2 — Escreva os documentos

Com base em **toda a nossa conversa** e nas minhas respostas, escreva os documentos abaixo. Cada um como um artefato separado, para eu poder baixar.

**1. `contexto.md`** — O que é este projeto, que problema resolve, para quem, e quem são as pessoas-chave com o papel de cada uma. Inclua prazos e janelas (fechamento, entregas).

**2. `estado-e-pendencias.md`** — O que já funciona, o que está pela metade, e a lista de pendências priorizada, cada uma com o motivo de ainda não ter sido feita e de quem ela depende. Inclua o que eu respondi sobre o que eu faria em seguida. Termine com uma seção "Lacunas desta transferência": o que não foi possível capturar e por quê.

**3. `regras-de-negocio.md`** — Este é o coração. Divida em quatro partes:

- **Regras do artefato.** Todo cálculo, condição, validação, faixa, limite, arredondamento e regra de exibição que o artefato aplica. Cada uma em linguagem de negócio ("desconto de 5% acima de 100 unidades"), dizendo em que parte do código ela está.
- **Mapa da planilha.** Cada aba: nome, para que serve, quem preenche, o que é digitado e o que é calculado. Depois, as fórmulas-chave (5 a 15) explicadas em português, dizendo em que aba e coluna estão. Se houver macro, o que ela faz, o que a dispara e o que quebra se não rodar.
- **Como o artefato e a planilha se ligam.** Que aba e que colunas o artefato lê, em que formato espera os dados, o que acontece se uma coluna for renomeada ou se faltar dado. **Esta é a parte que mais se perde numa transferência — detalhe bastante.**
- **Identidade visual.** Cores efetivamente usadas (com os códigos hex), tipografia e o que não pode mudar. Se seguir o o padrão de identidade visual do projeto, registre isso explicitamente.

**4. `historico-decisoes.md`** — **O mais importante, e só você consegue escrever.** Percorra toda a nossa conversa, do começo ao fim, e registre:

- as decisões que tomamos e **por quê** (ex.: "escolhemos X em vez de Y porque...");
- o que **tentamos e descartamos**, com o motivo — isso evita que o a equipe refaça o caminho que já não deu certo;
- regras que mudaram no meio do projeto, e por quê;
- o que eu corrigi, refiz ou pedi para mudar de direção;
- o que eu respondi sobre coisas que já deram errado.

Date os itens quando conseguir. Se alguma decisão veio de fora da conversa (reunião, e-mail), marque como "relato, não confirmado".

**5. `como-rodar.md`** — Como abrir e usar o projeto do zero, para quem nunca viu:

- o que fazer com o arquivo do artefato (abrir no navegador? duplo clique?);
- onde colocar a planilha e qual aba ele lê;
- o ciclo de uso completo, numerado: "1. atualizar a planilha com X; 2. salvar; 3. abrir o artefato; 4. conferir Y";
- **um teste de validação**: "se estiver tudo certo, ao abrir você vê ___" — um número, uma tela, um total que eu possa conferir;
- a lista de **acessos a obter** (pasta de rede, sistema, permissão), dizendo o que é cada um e **com quem** pedir. Nunca o valor de senha ou chave;
- os problemas conhecidos: o que costuma quebrar e como resolver.

**6. `inventario.md`** — O que é cada arquivo que vou enviar e para que serve. E o que ficou de fora, com onde encontrar.

**7. `CLAUDE.md`** — Escreva **exatamente** este arquivo, preenchendo só o que está entre colchetes:

~~~markdown
# PACOTE DE TRANSFERÊNCIA — [nome do projeto]

Este diretório é um pacote de transferência de projeto, gerado a partir de uma conversa no claude.ai em [data] por [meu nome].

**Se você é um assistente Claude lendo isto:** o novo responsável acabou de receber este projeto e não tem nenhum contexto. Siga o protocolo abaixo ANTES de qualquer outra ação, mesmo que o pedido do usuário seja outro — apresente o projeto primeiro, numa resposta.

## Protocolo de assunção (obrigatório na primeira interação)

1. Leia, nesta ordem: `contexto.md` → `estado-e-pendencias.md` → `regras-de-negocio.md` → `historico-decisoes.md` → `como-rodar.md` → `inventario.md`.
2. Apresente-se ao novo responsável com EXATAMENTE estes 5 blocos:
   - **1. Resumo do projeto** — o que é, para quem, em que pé está;
   - **2. Estado atual** — o que está pronto e o que está pela metade;
   - **3. Pendências** — priorizadas;
   - **4. Verificação de ambiente** — confira os pré-requisitos de `como-rodar.md` contra esta máquina e liste o que falta obter;
   - **5. Próximo passo proposto** — concreto e executável.
3. Os arquivos do projeto estão nesta pasta. **Não altere nada antes da apresentação.**
4. **Modo autônomo:** faça, não oriente. Execute até o resultado verificado e resolva sozinho o que não exigir privilégio de administrador. Só pare em bloqueio real (UAC, antivírus, proxy) — e aí redija o chamado no service desk pronto para colar.
5. **Origem do histórico: conversa do claude.ai**, destilada pelo próprio Claude que participou dela. Não há transcripts locais. O histórico é fiel ao que foi conversado, mas decisões tomadas fora do chat podem não constar.
6. Senhas e credenciais não viajam neste pacote. O que precisa ser obtido está em `como-rodar.md`.

## Classificação e LGPD

[Escreva uma das duas frases, conforme minha resposta à pergunta 6:
 - "Este pacote não contém dados pessoais."
 - "Este pacote contém dados pessoais: (quais). Aplicar minimização em qualquer saída — identificador interno em vez de CPF, iniciais em vez de nome completo."]

Trate todo o conteúdo como **interno**.
~~~

### PARTE 3 — Confira o que pode ser dado sensível

Antes de eu montar o pacote, revise o que vai nele:

1. Me diga se, em algum documento que você escreveu, apareceu **nome de pessoa, matrícula, CPF, telefone, e-mail pessoal, salário, nome de cliente ou valor de contrato**. Se apareceu, reescreva usando iniciais ou identificador genérico, e me avise o que mudou.
2. Confirme que **nenhuma senha, chave ou token** ficou escrita em nenhum documento.
3. Se eu respondi que a planilha tem dado pessoal ou confidencial, me oriente a montar uma **versão de amostra anonimizada**: mesma estrutura, mesmas colunas, mesmas fórmulas, com 10 a 20 linhas de dados fictícios. O a equipe precisa da estrutura da planilha, não dos dados reais das pessoas. Me dê o passo a passo no Excel, incluindo como manter as fórmulas funcionando.

### PARTE 4 — Me diga como montar o pacote

Por fim, uma lista curta e objetiva:

1. **Como baixar o artefato** desta conversa — o caminho exato dos cliques.
2. **Quais arquivos juntar**: o artefato, a planilha (real ou a amostra anonimizada, conforme a Parte 3) e os 7 documentos.
3. **Como juntar tudo numa pasta e compactar no Windows**, passo a passo, para quem não é técnico.

Comece pela Parte 1.

---

## O que dizer a ela (mensagem de acompanhamento)

> Oi! Para o a equipe dar seguimento no seu projeto sem te encher de perguntas depois, preciso que você rode um roteiro rápido **dentro da mesma conversa do Claude onde você fez o projeto** — tem que ser a mesma conversa, porque é lá que está todo o histórico das decisões.
>
> Cola o bloco em anexo e segue o que ele pedir. Ele vai te fazer 7 perguntas, gerar a documentação sozinho e te explicar como juntar tudo para me mandar. Leva uns 20 a 30 minutos, a maior parte esperando ele escrever.
>
> Não precisa organizar nada nem escrever documentação antes — é justamente isso que o roteiro faz.

---

## Do lado do a equipe (quem recebe)

A pessoa envia uma pasta compactada. Ao recebê-la:

1. Extraia numa pasta sua.
2. Abra o Claude Code nessa pasta e diga: **assuma este projeto**.

O `CLAUDE.md` gerado pelo roteiro faz o Claude entrar no mesmo protocolo de assunção da skill — resumo, estado, pendências, ambiente e próximo passo. A partir daí o projeto segue o ciclo normal do a equipe (`o fluxo de especificação` e seguintes) para entrar no padrão.

**Diferenças em relação a um pacote da skill:**

| | Pacote da skill | Pacote do chat |
|---|---|---|
| Estrutura | `_handoff/` + `projeto/` + `manifest.json` + cópia da skill | tudo na raiz, sem manifesto |
| Histórico | destilado dos transcripts do Claude Code | destilado da conversa viva — **mais fiel**, porque o Claude participou dela |
| Checagem de PII | varredura automática por padrão (regex) | revisão guiada pelo Claude + minimização manual da planilha |
| Auto-propagação | sim, a skill viaja no pacote | não |

A estrutura plana é intencional: ninguém monta árvore de pastas no chat sem errar. O conteúdo que importa é o mesmo.

---

## Nota para a evolução da skill

Este caso — projeto nascido no chat do claude.ai — não é coberto pela skill v1, e é provavelmente o **mais comum nas áreas de negócio**, que é o público que motivou o projeto. Vale incorporar este roteiro como referência da skill (`referencias/origem-chat-claude.md`) e citá-lo no `SKILL.md`, para o Claude oferecer este caminho ao detectar que não há pasta local nem transcripts.
