"""Parametros de execucao do robo. Tudo que muda de ambiente vem de variavel de ambiente.

Nenhuma credencial mora aqui. A conta de servico e a credencial de SMTP sao
resolvidas em tempo de execucao a partir do ambiente do usuario de servico
(ver .env.example e docs/notas-operacao.md).
"""

import os
from dataclasses import dataclass, field
from datetime import date, timedelta

try:  # opcional - em producao as variaveis ja estao no perfil do usuario de servico
    from dotenv import load_dotenv

    load_dotenv()
except ImportError:  # pragma: no cover
    pass

# Centros de custo que NAO entram na conciliacao.
# Nao remover sem falar com a Controladoria (ver historico do projeto).
EXCECOES_CENTRO_CUSTO = ["CC-4410", "CC-4415", "CC-4802"]

# Situacoes aceitas no export do sistema Gama.
SITUACOES_VALIDAS = ["AUTORIZADA"]

# Retencao de ISS: 5% sobre o valor bruto, somente a partir do piso abaixo.
ALIQUOTA_ISS = 0.05
PISO_RETENCAO_ISS = 5000.00


@dataclass
class Config:
    data_referencia: date
    dry_run: bool = False
    pasta_entrada: str = ""
    pasta_saida: str = ""
    prefixo_entrada: str = "NF_SERVICO_"
    tentativas_espera: int = 3
    intervalo_espera_seg: int = 90
    smtp_host: str = ""
    smtp_porta: int = 25
    smtp_usuario: str = ""
    smtp_cred: str = ""
    destinatarios: list = field(default_factory=list)


def data_referencia_padrao(hoje=None):
    """D-1 corrido.

    ATENCAO: e D-1 de calendario, sem tratar fim de semana. Na segunda-feira o
    export do Gama traz o movimento de sexta + fim de semana, mas o robo rotula
    tudo como domingo. Aceito provisoriamente pela Controladoria - ver pendencias.
    """
    hoje = hoje or date.today()
    return hoje - timedelta(days=1)


def carregar(data_ref=None, dry_run=False):
    ref = date.fromisoformat(data_ref) if data_ref else data_referencia_padrao()
    saida_default = os.getenv("RPA_PASTA_SAIDA", "dados/saida")
    return Config(
        data_referencia=ref,
        dry_run=dry_run,
        pasta_entrada=os.getenv("RPA_PASTA_ENTRADA", "dados/entrada"),
        pasta_saida="dados/saida-teste" if dry_run else saida_default,
        tentativas_espera=int(os.getenv("RPA_TENTATIVAS_ESPERA", "3")),
        intervalo_espera_seg=int(os.getenv("RPA_INTERVALO_ESPERA_SEG", "90")),
        smtp_host=os.getenv("RPA_SMTP_HOST", ""),
        smtp_porta=int(os.getenv("RPA_SMTP_PORTA", "25")),
        smtp_usuario=os.getenv("RPA_SMTP_USUARIO", ""),
        smtp_cred=os.getenv("RPA_SMTP_CRED", ""),
        destinatarios=[
            d.strip()
            for d in os.getenv("RPA_DESTINATARIOS", "controladoria.alfa@exemplo.local").split(";")
            if d.strip()
        ],
    )
