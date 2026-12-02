# Como rodar — {{NOME_PROJETO}}

<!-- O receptor deve conseguir executar/abrir o projeto seguindo SÓ este arquivo, sem falar com quem saiu. Caminhos sempre relativos à raiz do pacote. -->

## Pré-requisitos

| Requisito | Versão/detalhe | Como verificar | Se não tiver |
|---|---|---|---|
| {{ex.: Python}} | {{3.11+}} | {{python --version}} | {{instalação exige admin → chamado no service desk}} |

## Acessos e credenciais a obter (NÃO estão no pacote)

| O que | Para quê | Com quem obter |
|---|---|---|
| {{ex.: acesso ao SQL Server a empresa, base X}} | {{leitura da tabela Y}} | {{TI / dono do sistema}} |

## Passo a passo de execução

```
{{comandos prontos para colar, na ordem. Para Excel/BI: passos de abertura e ciclo de uso.}}
```

## Smoke de validação — "como sei que está funcionando"

{{O teste mais simples que prova que o ambiente está ok. Ex.: "abrir projeto/index.html e a tela inicial renderizar com o logo"; "rodar python main.py --dry-run e ver 'OK: 12 registros simulados'"; "abrir o .pbix e a medida Receita Total exibir valor no visual de cartão".}}

## Problemas conhecidos e soluções

| Sintoma | Causa | Solução |
|---|---|---|
| {{o que costuma quebrar}} | {{causa}} | {{fix conhecido}} |
