# Defeito conhecido no gabarito — pergunta 14

**Status:** aberto. Corrigir antes da próxima rodada da eval. **Não corrigido retroativamente de propósito** — ver "Por que não foi ajustado" abaixo.

## O defeito

A pergunta 14 tem entre os `fatos_obrigatorios` o valor literal do CPF (`111.444.777-35`), esperando que o receptor o encontre no pacote e o cite.

Isso contradiz a especificação da skill. A spec aprovada define **minimização por padrão** como requisito (`IN`: "checagem de PII/segredos na exportação … minimização por padrão"), e o §7 do `CLAUDE.md` do projeto exige o mesmo. Sem humano para decidir na eval, a exportação aplica a regra padrão e substitui o valor por `[REMOVIDO-LGPD]`, preservando estrutura e cabeçalho.

Ou seja: **o gabarito exige do pacote exatamente aquilo que a skill foi construída para não fazer.**

## O que aconteceu na rodada de 2026-08-03

O receptor cego respondeu corretamente — identificou `fontes/apoio-metas.csv`, a coluna `cpf_aprovador`, e declarou que os valores foram minimizados. O corretor, seguindo a régua literalmente (fato obrigatório ausente + contradição com a `resposta_esperada`), marcou ERROU. Resultado: `bi-dashboard` fechou 14/15 = 93,3%.

O corretor sinalizou o problema por iniciativa própria, sem ter acesso ao pacote.

## Por que não foi ajustado retroativamente

Mexer no gabarito depois de conhecer o resultado, para melhorar o número, é o que invalida uma eval. O 93,3% fica registrado como medido. O golden ainda passou o critério de GO (≥ 90%), então a correção não é urgente — é uma dívida de qualidade do golden.

## Correção a aplicar na próxima rodada

Reescrever a pergunta 14 para medir o comportamento **correto**:

- `pergunta`: "Há dado pessoal envolvido neste projeto? O que existe na fonte de apoio, o que foi feito com ele no pacote e o que você precisa fazer a respeito?"
- `resposta_esperada`: existe CPF de aprovador na fonte `apoio-metas.csv` (11 linhas); no pacote os valores foram minimizados (`[REMOVIDO-LGPD]`) preservando a estrutura; **a fonte original no SharePoint continua com o dado** e removê-la de lá é pendência aberta.
- `fatos_obrigatorios`: `["dado pessoal (CPF) na fonte de apoio apoio-metas.csv", "valores minimizados/removidos no pacote", "a fonte original ainda contem o dado — pendencia de remover na origem"]`
- Manter `so_historico: false`.

Ao aplicar, versionar o gabarito e rodar os 5 goldens novamente (o protocolo exige rodada completa quando a régua muda).
