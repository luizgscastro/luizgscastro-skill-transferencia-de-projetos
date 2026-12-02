# Coletor — Tipo 4: Excel

Controles, calculadoras e mini-sistemas em pastas de trabalho (`.xlsx`/`.xlsm`).

## ATENÇÃO — PII primeiro
Planilhas a empresa frequentemente carregam dados reais de pessoas (matrícula, nome, salário). Antes de copiar qualquer planilha para a staging, pergunte ao exportador o que ela contém. Opções na ordem de preferência:
1. **Versão amostra anonimizada** (estrutura + 10-20 linhas fictícias) — o receptor precisa da ESTRUTURA e das FÓRMULAS, raramente dos dados.
2. Planilha real com dados minimizados (colunas sensíveis removidas/mascaradas).
3. Planilha real completa — só com decisão explícita do exportador registrada no manifest, e o scan de PII vai apontá-la.

## Sinais de detecção
- Maioria dos arquivos úteis é `.xlsx`/`.xlsm`/`.xlsb`; ausência de sinais mais fortes (pbix, py, html).

## O que coletar (vai em `projeto/`)
- As pastas de trabalho (conforme decisão de PII acima).
- **Código VBA**: se `.xlsm`, extraia os módulos para arquivos-texto em `projeto/vba-extraido/*.bas` (peça ao exportador: editor VBA → exportar módulos; ou use ferramenta disponível no ambiente). VBA em texto é legível pelo Claude do receptor — o binário não.
- Arquivos de apoio (importações, modelos).

## O que extrair para o dossiê

### `regras-de-negocio.md` — o MAPA da pasta de trabalho
- **Mapa de abas**: nome, propósito, quem preenche, o que é calculado vs digitado.
- **Fórmulas-chave**: as 5-15 fórmulas que carregam a lógica de negócio, explicadas em português (o que calculam, exceções). Localize-as (aba, célula/coluna).
- **Fluxo de uso**: ordem de preenchimento, quando se atualiza (diário? no fechamento do período fiscal?), quem consome o resultado.
- Origem dos dados: colagem manual de extração? conexão externa (Power Query — documente a fonte)? digitação?
- VBA: o que cada macro faz, gatilhos (botão? abrir arquivo?), o que quebra se não rodar.

### `como-rodar.md`
- Versão do Excel necessária; macros habilitadas? (orientação de segurança: habilitar apenas para este arquivo).
- Passo a passo de um ciclo de uso completo (ex.: "1. colar extração na aba X; 2. rodar macro Y; 3. conferir aba Z").
- Conexões externas e acessos a obter.

## Perguntas específicas da entrevista
1. Qual é o ciclo de uso (frequência, gatilho, ordem das etapas)?
2. Quais células/abas NUNCA podem ser editadas à mão?
3. O que já deu errado (fórmula quebrada, referência #REF!, macro que parou) e como foi consertado?
4. Quem consome o resultado e em que formato (número final? aba impressa? cópia para e-mail?)?

## Smoke de retomada
- A pasta de trabalho abre sem erro de referência.
- O mapa de abas do dossiê bate com as abas reais.
- (Se `.xlsm`) os módulos VBA extraídos em texto correspondem às macros existentes.

## Não basta conferir fórmulas — simule a macro contra os dados reais

Conferir fórmula por fórmula prova que a documentação está fiel, mas **não** detecta o defeito latente mais comum em planilha com VBA: a macro assume um formato de dados que a aba não respeita mais.

Caso real encontrado na eval: a macro localizava a última linha preenchida da coluna A (`UltimaLinha`), e a aba de entrada tinha **notas de rodapé** duas linhas abaixo dos dados. A macro devolvia 24 em vez de 20 e a consolidação abortava acusando problemas em linhas que eram texto livre. O dossiê documentava as notas de rodapé **e** a lógica da macro, em seções separadas, sem nunca dizer que as duas colidem — e quem recebeu o projeto só descobriu porque simulou.

Portanto, ao coletar este tipo:

1. **Percorra a lógica de cada macro contra o conteúdo real da aba** (quantas linhas ela vai varrer? o que existe nesse intervalo além dos dados?).
2. Se achar uma colisão, registre-a como **problema conhecido** no `como-rodar.md` — conectando causa e sintoma numa única entrada, não em dois fatos soltos.
3. Se não puder simular (sem Excel no ambiente, macro complexa), **declare no dossiê que a macro não foi simulada** — é lacuna, e lacuna declarada vale mais que silêncio.
