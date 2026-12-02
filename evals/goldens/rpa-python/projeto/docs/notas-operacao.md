# Notas de operacao — Robo de Conciliacao Alfa

Ultima atualizacao: 26/06/2026.

## Onde roda

- Maquina: `VM-RPA-ALFA-01` (Windows Server, Python 3.11).
- Pasta: `D:\rpa\conciliacao-alfa` com venv em `.venv`.
- Conta de servico: `ALFA\svc-rpa-alfa` (tem leitura no share de entrada e
  escrita no de saida). Credencial fica no Agendador; quando expira, a tarefa
  falha silenciosamente com 0x8007052E — pedir renovacao a TI via service desk.
- Agendamento: diario, 06:15 (`agendamento/RoboConciliacaoAlfa.xml`).

## Janela e dependencia externa

O sistema Gama publica `NF_SERVICO_<AAAAMMDD>.xlsx` no share entre 05:40 e 06:05.
O robo tolera atraso de ate 4min30 (3 tentativas x 90s) e depois sai com codigo 2
enviando `[RPA Alfa] FALHA`. Ja aconteceu duas vezes em junho (o Gama atrasou o
job das 05:40); nos dois casos bastou rodar de novo a tarefa a mao mais tarde.

## Reprocessar

```
D:\rpa\conciliacao-alfa\.venv\Scripts\python.exe main.py --data-ref 2026-06-10
```

A saida sobrescreve o arquivo do dia (mesmo nome). ATENCAO: rodar duas vezes
manda DOIS e-mails para a Controladoria — nao ha trava de execucao unica.
O integrador do ERP tambem reprocessa o arquivo se o timestamp mudar, o que
duplica o lancamento se ele ja tiver importado. Antes de reprocessar um dia ja
importado, avisar a Controladoria.

## Como saber que falhou

- E-mail `[RPA Alfa] FALHA <data>` para a Controladoria e para o a equipe.
- Historico da tarefa no Agendador (codigo de saida 2, 3 ou 4).
- Nao existe monitoramento ativo: se a VM estiver desligada, ninguem e avisado.
  A Controladoria costuma perceber pela ausencia do e-mail diario.

## Pendencias abertas

1. **Estorno (nota com valor negativo)** — hoje sai da conciliacao e vai para
   revisao manual. A regra definitiva ainda depende de resposta da Controladoria.
2. **Notificacao no Teams** — foi pedida, nao implementada. Existe webhook
   disponivel, falta decidir se substitui ou complementa o e-mail.
3. **Trava de execucao unica (lock)** — sem isso, duas execucoes no mesmo dia
   duplicam e-mail e podem duplicar lancamento no ERP.
4. **D-1 no fim de semana** — na segunda-feira o export traz sexta + fim de
   semana e tudo e rotulado como domingo. Aceito provisoriamente.
5. **Retry sem backoff** — 3 x 90s fixos; se o Gama atrasar mais que isso, e
   sempre trabalho manual.

## Coisas que nao se mexe sem falar com alguem

- A lista `EXCECOES_CENTRO_CUSTO` em `config.py`.
- Os assuntos dos e-mails em `notificador.py` (regra de caixa de entrada).
- O formato do CSV em `gerador_saida.py` (contrato com o integrador do ERP).
