# Controle de Horas Extras — unidade de exemplo

Planilha de apuração de horas extras e adicional noturno da **unidade de exemplo**, usada em cada
fechamento de folha. O resultado (aba `Resumo`) é enviado ao RH da unidade de exemplo até o dia 23.

Arquivo principal: `controle-horas.xlsx` (3 abas: `Entrada`, `Calculo`, `Resumo`).
Macros em `vba-extraido/Modulo1.bas` (o arquivo distribuído aos usuários é `.xlsm`;
esta cópia foi salva como `.xlsx` para transporte, ver "Limitações" abaixo).

## Ciclo de uso

Mensal, ciclo **21-20** (ex.: 21/06/2026 a 20/07/2026).

1. Extrair o relatório do relógio de ponto (CSV) — modelo em `importacoes/extracao-ponto-amostra.csv`.
2. Colar na aba `Entrada` **a partir da linha 3**.
3. Rodar a macro `ConsolidarApontamentos` (botão "Consolidar" na aba `Entrada`).
4. Conferir a aba `Resumo`: total a pagar e quantidade de alertas `EXCEDENTE`.
5. Enviar o `Resumo` ao RH usando `modelos/email-fechamento.txt`.

## Notas do responsável anterior (leia antes de mexer)

- **Não apague a linha 2 da aba `Entrada`.** Ela é a *linha-modelo* (matrícula `000000`) e a macro
  a usa como referência de formato e como âncora da primeira linha de dados. Se ela sair,
  `ConsolidarApontamentos` para de achar o início dos dados e as fórmulas da aba `Calculo`
  ficam deslocadas em uma linha (Calculo!linha2 aponta para Entrada!linha3).
- **Os parâmetros do cálculo estão em células soltas `K2:L10` da aba `Calculo`.** Havia uma aba
  `Parametros`, que foi removida em maio/2026 porque uma cópia da planilha circulou sem ela e
  gerou `#REF!` em toda a coluna de percentual. A solução na hora foi trazer os parâmetros para
  dentro da própria aba `Calculo`. Ficou feio, mas não quebra mais. Recriar a aba é pendência.
- O **teto de 10h/mês para o banco de horas** (parâmetro `teto_banco_horas_mes`, célula `L9`)
  foi definido pelo RH da unidade de exemplo. Não tenho o documento nem a ata — nunca me passaram nada
  por escrito, foi combinado verbalmente.
- Base de cálculo: a planilha usa **um único valor-hora de referência para todas as matrículas**.
  O salário base de referência acordado para a unidade de exemplo é de R$ 4.400,00 (célula `L6`),
  dividido por 220 horas → valor-hora de R$ 20,00. Isso é uma simplificação: quem ganha mais
  fica subestimado. Individualizar é a pendência nº 1.
- Nunca digite nada nas colunas **F a J** da aba `Calculo` nem em nenhuma célula da aba `Resumo` —
  tudo ali é fórmula.

## Dados pessoais

A chave é a **matrícula** (`A-1001`…), nunca nome ou CPF — foi decisão de minimização desde o
início, para a planilha poder circular por e-mail interno. Os dados desta cópia são fictícios.

## Limitações desta cópia

- O arquivo real é `.xlsm` (com macros embutidas). Esta cópia é `.xlsx` + os módulos exportados
  em `vba-extraido/`. Ao reconstituir o `.xlsm`, reimporte `Modulo1.bas` no editor VBA.
- Não há conexão externa (Power Query / ODBC). Toda entrada é colagem manual de CSV.

Contato do time: controle.horas@exemplo.local
