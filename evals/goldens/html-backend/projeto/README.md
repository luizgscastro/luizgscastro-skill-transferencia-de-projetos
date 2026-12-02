# Boletim de Medição de Serviços — unidade de exemplo

Tela local para lançar apontamentos de serviço do contrato Beta-2026 e calcular o
valor do boletim de medição. Front estático + API Flask, tudo rodando na estação
do próprio usuário (nada publicado, nada em servidor).

## Como rodar

Pré-requisito: Python 3.9.13 (versão homologada na estação — outra versão exige
chamado no service desk).

```
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements.txt
copy .env.example .env      # e preencher os valores
python api\app.py
```

Abrir <http://127.0.0.1:5057/>. O próprio Flask serve o `index.html` e a pasta
`assets/` — não abra o HTML por duplo-clique (as chamadas a `/api/...` falham).

O banco `api/medicoes.sqlite` é criado no primeiro run.

## Estrutura

| Caminho | O que é |
|---|---|
| `index.html` | tela única (formulário + memória de cálculo + tabelas) |
| `assets/app.js` | **validação** do formulário. Não calcula valor. |
| `assets/estilo.css` | identidade a empresa (Inter, cor de destaque, chip Indústria) |
| `api/app.py` | Flask: serve o front e expõe `/api/tabela`, `/api/medicoes` |
| `api/calculo.py` | **cálculo** — única fonte de verdade do valor a pagar |
| `api/tabela_precos.json` | tabela de preços vigente, trocada na mão todo mês |
| `legado/calculo.js` | código morto que **não pode ser apagado** (ver histórico) |

## Variáveis de ambiente

Ficam no `.env` (não versionado): `ALFA_API_KEY` e `DB_PASSWORD`. O modelo está em
`.env.example`; os valores saem do cofre da TI, via service desk.

## Pendências conhecidas

- `POST /api/fechamento` responde 501 — botão "Fechar período" está desabilitado.
- Exportação CSV para o Power BI não existe; hoje o Comercial copia da tela.
- Glosa de medição reprovada no END não está implementada (ver comentário em
  `api/calculo.py`).
