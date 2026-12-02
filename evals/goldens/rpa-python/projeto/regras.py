"""Regras de negocio da conciliacao. Este modulo e o coracao do robo.

Ordem das regras (importa: os descartes sao contados por motivo e a ordem
define em qual motivo a nota cai quando ela viola mais de uma regra):

    R1 - situacao: so entra nota com situacao AUTORIZADA. CANCELADA e REJEITADA
         sao descartadas silenciosamente (o Gama mantem as canceladas no export).
    R2 - centro de custo: notas dos centros de config.EXCECOES_CENTRO_CUSTO
         (CC-4410, CC-4415, CC-4802) NAO entram - esses centros sao rateados por
         outro processo da Controladoria e entrariam em duplicidade.
    R3 - estorno: valor_bruto negativo vai para revisao manual e NAO entra na
         saida. A regra definitiva ainda nao foi decidida (pendencia aberta).
    R4 - ISS retido: 5% do valor bruto quando valor_bruto >= R$ 5.000,00.
         Abaixo do piso a retencao e zero. valor_liquido = bruto - iss_retido.
    R5 - agrupamento: uma linha de saida por centro de custo, com quantidade de
         notas e os tres totais. Ordenado por centro de custo (o integrador do
         ERP nao ordena e a Controladoria confere na ordem do arquivo).
"""

import logging
from dataclasses import dataclass, field

from config import ALIQUOTA_ISS, EXCECOES_CENTRO_CUSTO, PISO_RETENCAO_ISS, SITUACOES_VALIDAS

log = logging.getLogger("rpa-alfa.regras")


@dataclass
class Resultado:
    data_referencia: object
    grupos: list = field(default_factory=list)
    validas: list = field(default_factory=list)
    descartes: dict = field(default_factory=dict)

    @property
    def qtd_validas(self):
        return len(self.validas)

    @property
    def qtd_descartadas(self):
        return sum(len(v) for v in self.descartes.values())

    @property
    def total_bruto(self):
        return round(sum(g["valor_bruto"] for g in self.grupos), 2)

    @property
    def total_iss(self):
        return round(sum(g["iss_retido"] for g in self.grupos), 2)

    @property
    def total_liquido(self):
        return round(sum(g["valor_liquido"] for g in self.grupos), 2)

    @property
    def sem_movimento(self):
        return self.qtd_validas == 0


def calcular_iss(valor_bruto):
    """R4 - retencao de 5% somente a partir do piso de R$ 5.000,00."""
    if valor_bruto < PISO_RETENCAO_ISS:
        return 0.0
    return round(valor_bruto * ALIQUOTA_ISS, 2)


def aplicar(linhas, cfg):
    descartes = {"situacao": [], "centro_custo_excecao": [], "estorno_valor_negativo": []}
    validas = []

    for linha in linhas:
        if linha["situacao"] not in SITUACOES_VALIDAS:  # R1
            descartes["situacao"].append(linha)
            continue
        if linha["centro_custo"] in EXCECOES_CENTRO_CUSTO:  # R2
            descartes["centro_custo_excecao"].append(linha)
            continue
        if linha["valor_bruto"] < 0:  # R3
            log.warning(
                "nota %s com valor negativo (%.2f) - revisao manual, fora da saida",
                linha["numero_nota"],
                linha["valor_bruto"],
            )
            descartes["estorno_valor_negativo"].append(linha)
            continue

        iss = calcular_iss(linha["valor_bruto"])
        validas.append(
            {
                **linha,
                "iss_retido": iss,
                "valor_liquido": round(linha["valor_bruto"] - iss, 2),
            }
        )

    # R5 - agrupamento por centro de custo
    acumulado = {}
    for nota in validas:
        g = acumulado.setdefault(
            nota["centro_custo"],
            {"centro_custo": nota["centro_custo"], "qtd_notas": 0, "valor_bruto": 0.0, "iss_retido": 0.0, "valor_liquido": 0.0},
        )
        g["qtd_notas"] += 1
        g["valor_bruto"] = round(g["valor_bruto"] + nota["valor_bruto"], 2)
        g["iss_retido"] = round(g["iss_retido"] + nota["iss_retido"], 2)
        g["valor_liquido"] = round(g["valor_liquido"] + nota["valor_liquido"], 2)

    grupos = [acumulado[k] for k in sorted(acumulado)]
    return Resultado(
        data_referencia=cfg.data_referencia,
        grupos=grupos,
        validas=validas,
        descartes=descartes,
    )
