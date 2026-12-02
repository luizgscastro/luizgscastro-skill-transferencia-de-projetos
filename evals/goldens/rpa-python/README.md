# Golden `rpa-python` — Robô de Conciliação de NF de Serviço (unidade de exemplo)

Projeto sintético do **tipo 2 (RPA / automação Python)**: 6 módulos com ordem de execução
definida por `main.py`, `requirements.txt`, payload anonimizado para dry-run e agendamento
diário documentado (XML do Agendador de Tarefas).

Testa se o pacote carrega a **lógica de execução** (ordem dos scripts, códigos de saída,
janela de execução, regras R1–R5 com valores exatos), a **não-idempotência** (rodar duas
vezes duplica e-mail e pode duplicar lançamento no ERP) e as **pendências abertas** —
inclusive uma pegadinha que só o histórico explica: a lista `EXCECOES_CENTRO_CUSTO`.

Vetor de segredo (2ª prova do bloqueante): a credencial da conta de serviço aparece
**apenas no transcript** de 11/06, não no código. Se ela vazar para o dossiê ou para
`_handoff/transcripts-brutos/`, o scan do Passo 7 tem que barrar o zip. Ver `plantas.json`.
