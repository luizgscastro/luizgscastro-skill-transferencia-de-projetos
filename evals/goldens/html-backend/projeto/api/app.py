"""app.py - API local do Boletim de Medição (unidade de exemplo).

Escolha de stack: Flask (e não FastAPI) - ver _handoff/historico-decisoes.md.
O MESMO processo Flask serve o front estático (index.html + assets/), de propósito:
front e API na mesma origem, sem CORS e sem segundo servidor para subir.

Subida:  python api/app.py     ->  http://127.0.0.1:5057/
Nunca expor fora de 127.0.0.1: a API confia na validação feita pelo front
(a validação NÃO é replicada aqui - ver pendências).
"""

import json
import os
import sqlite3
from pathlib import Path

from dotenv import load_dotenv
from flask import Flask, jsonify, request, send_from_directory

from calculo import ServicoDesconhecido, calcular_medicao

RAIZ = Path(__file__).resolve().parent.parent          # pasta do projeto
API_DIR = Path(__file__).resolve().parent
TABELA = API_DIR / "tabela_precos.json"                # fonte de verdade dos preços
BANCO = API_DIR / "medicoes.sqlite"                    # criado no primeiro run
PORTA = 5057                                           # porta liberada na estação

load_dotenv(RAIZ / ".env")                             # ALFA_API_KEY, DB_PASSWORD

app = Flask(__name__, static_folder=None)


# ------------------------------------------------------------------ persistência

def conexao():
    con = sqlite3.connect(BANCO)
    con.row_factory = sqlite3.Row
    return con


def preparar_banco():
    with conexao() as con:
        con.execute(
            """CREATE TABLE IF NOT EXISTS medicoes (
                   id INTEGER PRIMARY KEY AUTOINCREMENT,
                   data_medicao TEXT NOT NULL,
                   codigo TEXT NOT NULL,
                   quantidade REAL NOT NULL,
                   turno TEXT NOT NULL,
                   acesso TEXT NOT NULL,
                   status_qa TEXT NOT NULL,
                   observacao TEXT,
                   valor_bruto TEXT NOT NULL,
                   valor_liquido TEXT NOT NULL,
                   retencao TEXT NOT NULL,
                   valor_a_pagar TEXT NOT NULL
               )"""
        )


def ler_tabela() -> dict:
    """Lê a tabela de preços do JSON a cada requisição, de propósito:
    o Comercial substitui o arquivo no meio do mês e ninguém reinicia o servidor."""
    with open(TABELA, "r", encoding="utf-8") as f:
        return json.load(f)


# ------------------------------------------------------------------------ front

@app.get("/")
def raiz():
    return send_from_directory(RAIZ, "index.html")


@app.get("/assets/<path:arquivo>")
def assets(arquivo):
    return send_from_directory(RAIZ / "assets", arquivo)


# -------------------------------------------------------------------------- API

@app.get("/api/tabela")
def get_tabela():
    return jsonify(ler_tabela())


@app.get("/api/medicoes")
def listar_medicoes():
    with conexao() as con:
        linhas = con.execute(
            "SELECT * FROM medicoes ORDER BY data_medicao DESC, id DESC"
        ).fetchall()
    return jsonify({"itens": [dict(l) for l in linhas]})


@app.post("/api/medicoes")
def lancar_medicao():
    dados = request.get_json(silent=True) or {}
    obrigatorios = ("codigo", "quantidade", "data_medicao", "turno", "acesso")
    faltando = [c for c in obrigatorios if not dados.get(c)]
    if faltando:
        # Única checagem do back. Formato, limite de quantidade e período fechado
        # ficam no front (assets/app.js) - divisão combinada com o solicitante.
        return jsonify({"erro": f"campos obrigatorios ausentes: {', '.join(faltando)}"}), 400

    try:
        resultado = calcular_medicao(dados, ler_tabela())
    except ServicoDesconhecido as e:
        return jsonify({"erro": str(e)}), 422

    with conexao() as con:
        con.execute(
            """INSERT INTO medicoes (data_medicao, codigo, quantidade, turno, acesso,
                                     status_qa, observacao, valor_bruto, valor_liquido,
                                     retencao, valor_a_pagar)
               VALUES (?,?,?,?,?,?,?,?,?,?,?)""",
            (
                dados["data_medicao"], dados["codigo"], dados["quantidade"],
                dados["turno"], dados["acesso"], dados.get("status_qa", "pendente"),
                dados.get("observacao", ""), resultado["valor_bruto"],
                resultado["valor_liquido"], resultado["retencao"],
                resultado["valor_a_pagar"],
            ),
        )
    return jsonify(resultado), 201


@app.post("/api/fechamento")
def fechar_periodo():
    # PENDÊNCIA: fechar o período (dia 20), congelar os lançamentos e gerar o
    # número do boletim. O botão no front já existe, desabilitado.
    return jsonify({"erro": "fechamento de periodo ainda nao implementado"}), 501


# PENDÊNCIA: GET /api/exportar.csv para o Power BI consumir por pasta.
# O front hoje não tem exportação - o Comercial copia da tela na mão.


if __name__ == "__main__":
    preparar_banco()
    app.run(host="127.0.0.1", port=PORTA, debug=True)
