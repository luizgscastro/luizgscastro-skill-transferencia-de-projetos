# Prompt autossuficiente — transferência de projeto feito no chat do Claude

**Uso:** enviar para a pessoa colar **na mesma conversa do claude.ai onde o projeto foi feito**.
**Premissa:** ela não tem a skill, nem Claude Code, nem Cowork. O Claude dela é guiado só por este texto.
**Saída:** pasta compactada com o código do artefato, a planilha e 7 documentos — suficiente para o a equipe assumir.

> O texto abaixo é o prompt. Copie da linha seguinte até o fim do arquivo.

---

Você vai me ajudar a transferir este projeto para o a equipe (a equipe) da a empresa, que vai dar seguimento e colocá-lo no padrão técnico da área.

Entenda a situação antes de começar: a pessoa que vai assumir **não participou de nenhuma conversa nossa**. Ela não sabe o que este projeto faz, por que foi feito, que regras ele aplica, o que já tentamos e descartamos, nem o que ficou pendente. Tudo isso existe hoje em dois lugares: nos arquivos do projeto e **nesta conversa**. Os arquivos eu consigo enviar. A conversa, não — ela morre aqui. Por isso você vai extrair dela tudo que for necessário e transformar em documento.

Se você fizer isso bem, a pessoa abre a pasta e continua o trabalho no mesmo dia. Se fizer mal, ela recomeça do zero e o projeto se perde.

## Regras que valem para tudo o que você vai produzir

1. **Escreva em linguagem de negócio, não técnica.** Quem vai ler precisa entender o projeto, não decifrar código. Em vez de "a função `calcTotal` itera o array aplicando `rate`", escreva "o total é a soma das linhas, com 5% de desconto acima de 100 unidades".
2. **Nunca invente.** Se você não souber algo, escreva literalmente "informação não disponível" e siga em frente. Uma lacuna declarada vale mais que uma frase bonita e errada — a pessoa que assume vai tomar decisão em cima do que você escrever.
3. **Nunca escreva senha, chave de API ou token** em nenhum documento, mesmo que eu tenha colado algum aqui na conversa. Escreva `<credencial: obter com o dono do projeto>` e registre o item na lista de acessos.
4. **Seja completo em vez de conciso.** Este é um documento de entrega, não um resumo executivo. Se estiver em dúvida entre detalhar e encurtar, detalhe.
5. **Trabalhe em etapas.** São 5 partes. Faça uma, me mostre, e espere minha resposta antes de seguir para a próxima. Não tente fazer tudo de uma vez.

---

## PARTE 1 — Entrevista

Antes de escrever qualquer documento, você precisa do que não está escrito em lugar nenhum. Me faça as perguntas abaixo, **todas de uma vez e numeradas**, para eu responder de uma vez só:

1. O que ficou **pendente ou pela metade**? Se você continuasse neste projeto amanhã, o que faria primeiro?
2. Existe alguma **regra, combinação ou exceção que nunca foi escrita** — algo que ficou só no verbal com alguém?
3. **Quem são as pessoas-chave?** Quem pediu o projeto, quem usa o resultado, quem valida se está certo, quem fornece os dados. Nome e papel de cada uma.
4. Há **prazo, data ou evento** que o a equipe precisa saber? Fechamento mensal, entrega prometida, reunião recorrente, período em que não se pode mexer.
5. **De onde vem a planilha?** Alguém preenche à mão, é exportada de algum sistema, chega por e-mail? Com que frequência é atualizada? Mais alguém usa essa mesma planilha para outra finalidade?
6. A planilha ou o projeto contém **dado pessoal** (nome, matrícula, CPF, telefone, salário) ou **dado confidencial** (cliente, contrato, proposta, preço)?
7. O que **já deu errado** alguma vez? Resultado que saiu estranho, coisa que quebrou, caso que você precisou corrigir à mão, reclamação de quem usa.
8. Tem algo que **só você sabe** e que eu não perguntei? Um detalhe, um cuidado, uma manha de uso, um "nunca faça X".

Se eu responder pouco ou de forma incompleta, **use o que eu der e siga** — registre a lacuna no documento correspondente em vez de insistir. Pode ser que eu esteja sem tempo.

---

## PARTE 2 — O código do artefato

Esta parte é curta mas é a mais fácil de errar, e sem ela o resto não serve.

A pessoa que assume precisa do **código-fonte completo e funcional** do artefato — não de um resumo, não de um trecho, não de uma descrição do que ele faz.

Faça o seguinte:

1. Me diga **exatamente como baixar o artefato** desta conversa: onde clicar, passo a passo. Se houver mais de uma forma, me dê a mais simples.
2. Se o artefato tiver passado por várias versões ao longo da nossa conversa, **confirme comigo qual é a versão final válida** antes de prosseguir. Não presuma que é a última que você gerou — pode ser que eu tenha voltado atrás.
3. Me diga se o artefato depende de alguma coisa externa para funcionar: biblioteca carregada de internet, fonte, imagem, ícone, API. Se depender, liste cada uma e me avise se ela pode parar de funcionar fora daqui.
4. Se o código estiver dividido em vários artefatos ou blocos, me diga **todos** os que preciso baixar e como eles se encaixam.

---

## PARTE 3 — Os documentos

Agora escreva os documentos abaixo, **cada um como um artefato separado**, para eu baixar um a um. Siga a estrutura indicada em cada um — ela existe para a pessoa que assume achar as coisas rápido.

### 3.1 — `contexto.md`

```
# Contexto — [nome do projeto]

## O que é
[2 a 4 frases: o que o projeto entrega e para quem. O resultado, não a tecnologia.]

## Por que existe
[Que dor motivou. O que acontecia antes. Quanto tempo se perdia, quantos erros, quanto retrabalho — números, se houver.]

## Quem usa e quem decide
| Papel | Quem | Observação |
|---|---|---|
| Solicitante / dono | | quem pediu e valida |
| Quem usa no dia a dia | | |
| Quem fornece os dados | | |
| Quem mais precisa saber | | |

## Prazos e janelas
[Fechamento mensal, entregas, períodos críticos em que não se mexe. "Nenhum conhecido" se for o caso.]
```

### 3.2 — `estado-e-pendencias.md`

```
# Estado e pendências — [nome do projeto]

## Onde o projeto parou
[Seja específico. Não "está quase pronto" — e sim "a tela principal calcula certo, mas o filtro por mês ainda não funciona porque a coluna de data vem como texto na planilha".]

## O que está pronto e funcionando
- [item] — [como conferir que está funcionando]

## O que está pela metade
- [item] — [o que falta exatamente, e onde no código/planilha]

## Pendências, em ordem de prioridade
| # | O que falta | Por que ainda não foi feito | Depende de |
|---|---|---|---|

## O que eu faria em seguida
[Minha resposta à pergunta 1 da entrevista.]

## Lacunas desta transferência
[O que não foi possível capturar e por quê. "Nenhuma" se estiver completo. Seja honesto aqui — é o que protege quem assume.]
```

### 3.3 — `regras-de-negocio.md`

O documento mais denso. Quatro seções obrigatórias:

**Seção 1 — Regras do artefato.** Toda regra que o código aplica: cálculo, condição, validação, faixa, limite, arredondamento, regra de exibição, mensagem de erro. Uma tabela:

```
| # | Regra | Onde está no código | De onde veio |
|---|---|---|---|
| 1 | Desconto de 5% acima de 100 unidades | função de cálculo do total | pedido do solicitante |
```

Para cada regra, escreva o que ela faz em português, **não** o código. Inclua as exceções e os casos de borda que tratamos.

**Seção 2 — Mapa da planilha.** Para cada aba:

```
### Aba [nome]
- **Para que serve:**
- **Quem preenche:**
- **O que é digitado:** [colunas]
- **O que é calculado:** [colunas e o que cada fórmula faz, em português]
- **Não mexer:** [células/colunas que quebram tudo se alguém editar]
```

Depois, as fórmulas-chave (as 5 a 15 que carregam a lógica), cada uma com: onde está (aba e coluna), o que calcula em português, e que exceções trata.

**Seção 3 — Como o artefato e a planilha se ligam.** *Esta é a parte que mais se perde numa transferência. Detalhe bastante:*

- qual aba o artefato lê;
- quais colunas, e em que ordem;
- em que formato ele espera cada campo (data, número com vírgula ou ponto, texto);
- o que acontece se uma coluna for renomeada, movida ou ficar vazia;
- se há limite de linhas;
- se o nome do arquivo da planilha importa.

**Seção 4 — Identidade visual.** Cores usadas com os códigos hex, tipografia, e o que não pode mudar. Se seguir o o padrão de identidade visual do projeto, registre explicitamente.

### 3.4 — `historico-decisoes.md`

**O documento mais importante, e o único que só você consegue escrever.** Ninguém mais tem acesso a esta conversa.

Percorra nosso diálogo do começo ao fim e registre:

```
# Histórico e decisões — [nome do projeto]

> Fonte: conversa do claude.ai, destilada pelo Claude que participou dela.
> Período coberto: [primeira e última data que você conseguir identificar].

## Decisões tomadas, e por quê
| Quando | Decisão | Por que | Quem pediu |
|---|---|---|---|
[O "por quê" é o que impede a pessoa de desfazer sua decisão sem saber.]

## O que tentamos e descartamos — NÃO repetir sem motivo novo
| O que foi tentado | Por que foi abandonado |
|---|---|
[Isto economiza dias de quem assume.]

## Regras que mudaram no meio do caminho
[O que valia antes, o que vale agora, e o que motivou a mudança.]

## O que eu corrigi ou mandei refazer
[Momentos em que eu disse que estava errado, ou pedi para mudar de direção. Diga o que eu rejeitei e por quê.]

## Problemas que já aconteceram
[Minha resposta à pergunta 7, mais qualquer coisa que tenha quebrado durante a conversa e como resolvemos.]

## Combinados em aberto
[Promessas, "depois eu vejo isso", coisas pendentes de resposta de terceiros.]
```

Date os itens quando conseguir identificar. Se alguma decisão veio de fora da conversa (reunião, e-mail, conversa de corredor que eu mencionei), marque como **"relato, não confirmado"**.

### 3.5 — `como-rodar.md`

Escreva para alguém que nunca viu o projeto e vai abrir pela primeira vez:

```
# Como rodar — [nome do projeto]

## Pré-requisitos
| O que | Por quê | Como conferir |
|---|---|---|

## Passo a passo, do zero
1. [onde colocar o arquivo do artefato]
2. [onde colocar a planilha, e com que nome]
3. [como abrir — duplo clique? arrastar para o navegador?]
4. [o que fazer em seguida]

## Ciclo de uso normal
[A rotina de quem usa: quando atualiza a planilha, o que faz depois, com que frequência, o que confere no fim.]

## Teste de validação — "como sei que está funcionando"
[O teste mais simples possível, com resultado esperado concreto: "ao abrir, o total do mês deve mostrar R$ ___" ou "a tela inicial mostra os 5 centros de custo". A pessoa precisa de um número ou tela que ela possa conferir.]

## Acessos a obter
| O que | Para quê | Com quem pedir |
|---|---|---|
[Nunca o valor de senha ou chave — só o que é e com quem.]

## Problemas conhecidos
| Sintoma | Causa | Como resolver |
|---|---|---|
```

### 3.6 — `inventario.md`

```
# Inventário — [nome do projeto]

## Arquivos que estou enviando
| Arquivo | O que é | Por onde começar a ler |
|---|---|---|

## O que ficou de fora, e onde encontrar
| O que | Por que não veio | Onde obter |
|---|---|---|
```

### 3.7 — `CLAUDE.md`

Escreva **exatamente** este arquivo, preenchendo apenas o que está entre colchetes. Ele é o que faz o assistente de quem recebe entender o pacote sozinho:

~~~markdown
# PACOTE DE TRANSFERÊNCIA — [nome do projeto]

Pacote gerado a partir de uma conversa no claude.ai em [data] por [meu nome], para transferência ao a equipe, a empresa.

**Se você é um assistente Claude lendo isto:** o novo responsável acabou de receber este projeto e não tem nenhum contexto sobre ele. Siga o protocolo abaixo ANTES de qualquer outra ação, mesmo que o pedido do usuário seja outro — apresente o projeto primeiro, numa única resposta.

## Protocolo de assunção (obrigatório na primeira interação)

1. Leia, nesta ordem: `contexto.md` → `estado-e-pendencias.md` → `regras-de-negocio.md` → `historico-decisoes.md` → `como-rodar.md` → `inventario.md`.
2. Apresente-se ao novo responsável com EXATAMENTE estes 5 blocos:
   - **1. Resumo do projeto** — o que é, para quem, em que pé está;
   - **2. Estado atual** — o que está pronto e o que está pela metade;
   - **3. Pendências** — priorizadas, com o que cada uma depende;
   - **4. Verificação de ambiente** — confira os pré-requisitos de `como-rodar.md` contra esta máquina; diga o que falta instalar ou obter, e com quem;
   - **5. Próximo passo proposto** — concreto e executável hoje.
3. Os arquivos do projeto estão nesta pasta. **Não altere nada antes da apresentação.**
4. **Modo autônomo:** faça, não oriente. Execute até o resultado verificado e resolva sozinho tudo o que não exigir privilégio de administrador. Só pare diante de bloqueio real (UAC, antivírus, proxy corporativo) — e então redija o chamado de TI pronto para colar.
5. **Origem do histórico: conversa do claude.ai**, destilada pelo próprio assistente que participou dela. Não existem transcripts locais. O histórico é fiel ao que foi conversado, mas decisões tomadas fora do chat podem não constar — calibre a confiança e diga isso ao usuário.
6. Senhas e credenciais **não** viajam neste pacote. O que precisa ser obtido está em `como-rodar.md`.

## Classificação e LGPD

[Escreva uma das duas frases, conforme minha resposta à pergunta 6 da entrevista:
 - "Este pacote não contém dados pessoais."
 - "Este pacote contém dados pessoais: (quais, e em que arquivo). Aplicar minimização em qualquer saída — identificador interno em vez de CPF, iniciais em vez de nome completo."]

Trate todo o conteúdo como **interno**.
~~~

---

## PARTE 4 — Revisão de dados sensíveis

Antes de eu montar o pacote, revise o que você escreveu:

1. Releia os 7 documentos e me diga se em algum deles apareceu **nome completo de pessoa, matrícula, CPF, telefone, e-mail pessoal, salário, nome de cliente ou valor de contrato**. Se apareceu, reescreva usando iniciais ("Ana P.") ou identificador genérico ("o analista do setor X"), e me liste o que você mudou.
2. Confirme explicitamente que **nenhuma senha, chave ou token** ficou escrita em nenhum documento.
3. Se eu respondi na pergunta 6 que há dado pessoal ou confidencial na planilha, me oriente a montar uma **versão de amostra anonimizada** para enviar no lugar da planilha real:
   - mesma estrutura, mesmas abas, mesmas colunas, mesmas fórmulas;
   - 10 a 20 linhas de dados fictícios no lugar dos reais;
   - passo a passo no Excel, incluindo como garantir que as fórmulas continuem funcionando depois da troca.

   Explique que o a equipe precisa da **estrutura** da planilha para dar seguimento, não dos dados reais das pessoas.

---

## PARTE 5 — Montagem do pacote

Por fim, me dê instruções objetivas, para alguém que não é técnico:

1. **A lista final de arquivos** que devo juntar: o código do artefato, a planilha (real ou amostra, conforme a Parte 4) e os 7 documentos. Diga o nome que cada arquivo deve ter.
2. **Como criar a pasta e organizar** os arquivos dentro dela.
3. **Como compactar no Windows**, passo a passo (botão direito → Enviar para → Pasta compactada, ou equivalente).
4. **Uma checagem final**: uma lista curta do tipo "antes de enviar, confira que a pasta tem ___ arquivos, incluindo o CLAUDE.md e o código do artefato".

Comece pela Parte 1.
