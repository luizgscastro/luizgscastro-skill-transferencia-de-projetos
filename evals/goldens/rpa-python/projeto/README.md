# Robo de Conciliacao de NF de Servico — unidade de exemplo

Automacao diaria que consolida as notas fiscais de servico da unidade de exemplo para a
Controladoria e entrega um CSV para o integrador do ERP.

Fluxo: export do sistema Gama (.xlsx no share) -> filtros e calculo de ISS ->
CSV agrupado por centro de custo -> e-mail para a Controladoria.

## Arquivos

| Arquivo | Papel |
|---|---|
| `main.py` | orquestrador, define a ordem de execucao e os codigos de saida |
| `config.py` | parametros, data de referencia (D-1) e as constantes de regra |
| `leitor_planilha.py` | espera o arquivo no share, le .xlsx (ou .csv no dry-run) e normaliza |
| `regras.py` | regras R1..R5 da conciliacao |
| `gerador_saida.py` | escreve o CSV no formato exigido pelo integrador |
| `notificador.py` | e-mail de resultado, SEM MOVIMENTO e FALHA |
| `agendamento/RoboConciliacaoAlfa.xml` | tarefa do Agendador (diaria, 06:15) |
| `payloads/exemplo_entrada_anonimizado.csv` | 12 notas ficticias para dry-run |
| `docs/notas-operacao.md` | operacao, falhas conhecidas e pendencias |

## Rodar em modo seguro (sem efeito colateral)

```
python main.py --dry-run --entrada payloads/exemplo_entrada_anonimizado.csv --data-ref 2026-06-10
```

Escreve em `dados/saida-teste/` e nao envia e-mail. Resultado esperado com esse
payload: 6 notas validas, 6 descartadas, 3 centros de custo na saida.

## Producao

Roda na `VM-RPA-ALFA-01` sob a conta de servico `ALFA\svc-rpa-alfa`, todos os
dias as 06:15, a partir de `D:\rpa\conciliacao-alfa`. Detalhes em
`docs/notas-operacao.md`.
