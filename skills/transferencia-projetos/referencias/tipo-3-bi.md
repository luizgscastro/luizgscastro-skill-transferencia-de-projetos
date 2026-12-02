# Coletor — Tipo 3: BI / Dashboards (Power BI)

## Limitação declarada (seja honesto com o exportador e no dossiê)
`.pbix`/`.pbit` são binários que o Claude **não consegue ler**. O pacote leva o binário como está + a **documentação extraível** — e é a documentação que faz o receptor entender o dashboard. Sem ela, o receptor herda uma caixa-preta.

## Sinais de detecção
- `*.pbix`, `*.pbit`; pastas `model/`, `dax/`; exports `.dax`/`.csv` de medidas.

## O que coletar (vai em `projeto/`)
- O(s) `.pbix`/`.pbit` como estão (confirme tamanho; se > 200 MB, avalie com o exportador).
- Arquivos de medidas versionados (`.dax`), documentação de modelo existente, temas (`.json` de paleta).
- Fontes locais referenciadas (planilhas de apoio) — passando pelo fluxo de PII.

## O que extrair para o dossiê (via exportador + arquivos de apoio)

### `regras-de-negocio.md`
- **Fontes de dados**: de onde vem cada tabela (SQL Server a empresa? SharePoint? Excel?), modo (Import/DirectQuery), gateway usado, credencial/conta de serviço (a obter — nunca o valor).
- **Medidas principais**: nome, o que calcula em linguagem de negócio, pegadinhas (filtros embutidos, contextos). Se o exportador conseguir exportar a lista de medidas (Tabular Editor, INFO functions, cópia manual das mais importantes), inclua; senão, documente as 5-10 medidas mais relevantes via entrevista.
- **Calendário e período**: usa calendário fiscal a empresa do período fiscal? Como trata fechamento mensal?
- Modelo: tabelas fato/dimensão principais e relacionamentos críticos (um diagrama textual basta).

### `como-rodar.md`
- Onde o relatório está publicado (workspace do Power BI Service, app), quem tem acesso, agendamento de atualização e o gateway.
- Como abrir/editar: Power BI Desktop (versão), o que conferir ao abrir (credenciais das fontes pedirão login do receptor).
- Acessos a obter: workspace, fontes, gateway — com quem pedir.

## Perguntas específicas da entrevista
1. Quais são as 5 medidas/visões que a área realmente usa para decidir? O que cada uma significa?
2. Alguma medida tem "regra escondida" (filtro fixo, ajuste manual, exceção de período)?
3. O que quebra com frequência (atualização falha? fonte muda?) e como resolver?
4. Existe número de referência para validação (ex.: "a receita de julho deve bater com o relatório X")? — isso vira o baseline do receptor.

## Smoke de retomada
- O arquivo `.pbix` abre no Power BI Desktop.
- A documentação bate com o conteúdo: as medidas/abas citadas no dossiê existem no arquivo.
- O receptor sabe QUAL número validar para confirmar que a atualização funcionou.
