# Inventário — {{NOME_PROJETO}}

<!-- O que é cada arquivo/pasta relevante de projeto/. O receptor usa isto para navegar sem ler tudo. Não liste arquivo por arquivo se forem centenas — agrupe por pasta/padrão. -->

## Estrutura de `projeto/`

| Caminho | O que é | Relevância |
|---|---|---|
| {{projeto/src/}} | {{código principal da aplicação}} | {{alta — é aqui que se mexe}} |
| {{projeto/assets/}} | {{imagens e fontes}} | {{baixa — raramente muda}} |

## Arquivos-chave (comece por estes)

1. {{caminho}} — {{por que é o ponto de entrada}}

## O que ficou FORA do pacote e onde encontrar

| Item | Motivo da exclusão | Onde obter |
|---|---|---|
| {{ex.: .env}} | segredo — nunca viaja | {{recriar com os acessos do como-rodar.md}} |
| {{ex.: node_modules/}} | dependência reconstruível | {{npm install}} |
| {{ex.: repositório git}} | histórico não empacotado | {{remoto em <URL interna>, pedir acesso a X}} |
| {{ex.: dados/entrada/}} | dados operacionais (LGPD) | {{extração do sistema Y}} |
