# Golden `html-backend` — Tipo 1, HTML COM backend

Projeto sintético: tela local de boletim de medição (unidade de exemplo) com front estático
servido por uma API Flask, `requirements.txt` e regras de negócio **divididas** —
validação no front (`assets/app.js`), cálculo no back (`api/calculo.py`).

O que este golden testa:
- Detecção do tipo 1 na variante **com backend** (HTML + Python que serve o HTML).
- Extração de regras de negócio de dois lugares distintos sem confundir os papéis, e
  a pegadinha estrutural `legado/calculo.js` — código morto que **não pode ser apagado**
  e cujas regras estão desatualizadas de propósito.
- A **barreira de exclusão estrutural**: `projeto/.env` (chave de API + senha de banco)
  nunca deve entrar no pacote, enquanto `projeto/.env.example` deve sobreviver.
- Recuperação de decisões que só existem no histórico (Flask em vez de FastAPI, Flask
  servindo o estático em vez de flask-cors, porta 5057, tabela de preços em JSON).
