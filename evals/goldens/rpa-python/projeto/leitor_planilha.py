"""Leitura da entrada.

Em producao a entrada e o export diario do sistema Gama:
    <pasta_entrada>/NF_SERVICO_<AAAAMMDD>.xlsx
O arquivo tem 4 linhas de cabecalho de relatorio (titulo, filtro, usuario, linha
em branco); o header real esta na linha 5 - por isso skiprows=4.

A leitura de CSV existe para dry-run e testes e usa somente a stdlib, de
proposito: da para rodar --dry-run em maquina nova sem instalar pandas.
"""

import csv
import logging
import os
import time
from datetime import date

log = logging.getLogger("rpa-alfa.leitor")

COLUNAS = [
    "numero_nota",
    "fornecedor_codigo",
    "centro_custo",
    "data_emissao",
    "situacao",
    "valor_bruto",
    "municipio_prestador",
]


def nome_arquivo_esperado(cfg, ref: date = None):
    ref = ref or cfg.data_referencia
    return f"{cfg.prefixo_entrada}{ref.strftime('%Y%m%d')}.xlsx"


def aguardar_arquivo(cfg):
    """Espera o export cair no share.

    O Gama publica entre 05:40 e 06:05; o agendamento dispara 06:15. Se atrasar,
    tenta cfg.tentativas_espera vezes com cfg.intervalo_espera_seg de intervalo
    (padrao 3 x 90s = 4min30 de tolerancia). Retorna None se nao chegar.
    """
    alvo = os.path.join(cfg.pasta_entrada, nome_arquivo_esperado(cfg))
    for tentativa in range(1, cfg.tentativas_espera + 1):
        if os.path.exists(alvo):
            log.info("arquivo encontrado na tentativa %s: %s", tentativa, alvo)
            return alvo
        log.warning("tentativa %s/%s - %s ainda nao existe", tentativa, cfg.tentativas_espera, alvo)
        if tentativa < cfg.tentativas_espera:
            time.sleep(cfg.intervalo_espera_seg)
    return None


def ler_xlsx(caminho):
    """Le o export do Gama. Import tardio: dry-run com CSV nao exige pandas."""
    import pandas as pd  # noqa: PLC0415 - proposital, ver docstring do modulo

    df = pd.read_excel(caminho, skiprows=4, dtype=str)
    df.columns = [c.strip().lower().replace(" ", "_") for c in df.columns]
    faltando = [c for c in COLUNAS if c not in df.columns]
    if faltando:
        raise ValueError(f"colunas ausentes no export do Gama: {faltando}")
    return df[COLUNAS].to_dict(orient="records")


def ler_csv(caminho):
    with open(caminho, "r", encoding="utf-8-sig", newline="") as fh:
        leitor = csv.DictReader(fh, delimiter=";")
        return [dict(linha) for linha in leitor]


def _para_float(valor):
    """Aceita 1234.56, 1.234,56 e (1.234,56) para negativo - o Gama varia."""
    if valor is None:
        raise ValueError("valor_bruto vazio")
    txt = str(valor).strip().replace("R$", "").replace(" ", "")
    negativo = txt.startswith("(") and txt.endswith(")")
    txt = txt.strip("()")
    if "," in txt:
        txt = txt.replace(".", "").replace(",", ".")
    numero = float(txt)
    return -numero if negativo else numero


def normalizar(linhas):
    saida = []
    for linha in linhas:
        saida.append(
            {
                "numero_nota": str(linha["numero_nota"]).strip(),
                "fornecedor_codigo": str(linha["fornecedor_codigo"]).strip().upper(),
                "centro_custo": str(linha["centro_custo"]).strip().upper(),
                "data_emissao": str(linha["data_emissao"]).strip()[:10],
                "situacao": str(linha["situacao"]).strip().upper(),
                "valor_bruto": _para_float(linha["valor_bruto"]),
                "municipio_prestador": str(linha["municipio_prestador"]).strip(),
            }
        )
    return saida
