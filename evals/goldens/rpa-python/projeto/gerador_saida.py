"""Escreve o CSV que o integrador do ERP consome.

Formato EXIGIDO pelo integrador do ERP (nao e escolha nossa):
    - delimitador ponto-e-virgula
    - encoding latin-1
    - decimal com virgula, sem separador de milhar
    - nome do arquivo conciliacao_<AAAAMMDD da data de referencia>.csv
      (data de referencia = D-1, NAO a data de execucao)
    - se nao houver movimento, o arquivo e gerado SO com o cabecalho: o
      integrador falha se nao encontrar o arquivo do dia.
"""

import logging
import os

log = logging.getLogger("rpa-alfa.saida")

CABECALHO = [
    "data_referencia",
    "centro_custo",
    "qtd_notas",
    "valor_bruto",
    "iss_retido",
    "valor_liquido",
]


def _fmt(valor):
    return f"{valor:.2f}".replace(".", ",")


def nome_arquivo(resultado):
    return f"conciliacao_{resultado.data_referencia.strftime('%Y%m%d')}.csv"


def gerar(resultado, cfg):
    os.makedirs(cfg.pasta_saida, exist_ok=True)
    caminho = os.path.join(cfg.pasta_saida, nome_arquivo(resultado))

    linhas = [";".join(CABECALHO)]
    ref = resultado.data_referencia.strftime("%d/%m/%Y")
    for g in resultado.grupos:
        linhas.append(
            ";".join(
                [
                    ref,
                    g["centro_custo"],
                    str(g["qtd_notas"]),
                    _fmt(g["valor_bruto"]),
                    _fmt(g["iss_retido"]),
                    _fmt(g["valor_liquido"]),
                ]
            )
        )

    with open(caminho, "w", encoding="latin-1", newline="") as fh:
        fh.write("\r\n".join(linhas) + "\r\n")

    log.info("%s linhas de dados escritas em %s", len(resultado.grupos), caminho)
    return caminho
