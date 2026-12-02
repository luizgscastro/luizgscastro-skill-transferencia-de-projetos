"""calculo.py - regras de CÁLCULO do boletim de medição (unidade de exemplo).

Única fonte de verdade do valor a pagar. O front NÃO replica nenhuma destas
contas (decisão fechada com a coordenação da unidade de exemplo - ver historico).

Ordem das contas:
    1. valor_bruto      = preco_unitario x quantidade
    2. adicional_noturno = 20% do valor_bruto, quando turno = "N"
    3. adicional_acesso  = 35% do valor_bruto, quando acesso = "corda"
       (os dois adicionais incidem sobre o BRUTO, nunca em cascata)
    4. valor_liquido     = bruto + adicionais
    5. retencao          = 5% do valor_liquido, SOMENTE se valor_liquido > R$ 10.000,00
    6. valor_a_pagar     = valor_liquido - retencao

Arredondamento: Decimal com ROUND_HALF_UP em 2 casas, aplicado em cada parcela
antes de somar (regra do Comercial: a memória de cálculo tem que fechar centavo
a centavo com a planilha que vai anexada ao boletim).
"""

from decimal import Decimal, ROUND_HALF_UP

ADICIONAL_TURNO_NOTURNO = Decimal("0.20")   # 20% - turno noturno
ADICIONAL_ACESSO_CORDA = Decimal("0.35")    # 35% - acesso por corda / altura
ALIQUOTA_RETENCAO = Decimal("0.05")         # 5%  - retencao contratual
LIMITE_RETENCAO = Decimal("10000.00")       # retencao só acima deste valor liquido

CENTAVOS = Decimal("0.01")


class ServicoDesconhecido(ValueError):
    """Código de serviço que não consta da tabela de preços vigente."""


def _q(valor: Decimal) -> Decimal:
    """Arredonda para 2 casas, meio para cima."""
    return valor.quantize(CENTAVOS, rounding=ROUND_HALF_UP)


def preco_unitario(codigo: str, tabela: dict) -> Decimal:
    for item in tabela["itens"]:
        if item["codigo"] == codigo:
            return Decimal(str(item["preco_unitario"]))
    raise ServicoDesconhecido(f"codigo {codigo} fora da tabela {tabela['versao']}")


def calcular_medicao(apontamento: dict, tabela: dict) -> dict:
    """Calcula um apontamento e devolve a memória de cálculo completa."""
    preco = preco_unitario(apontamento["codigo"], tabela)
    quantidade = Decimal(str(apontamento["quantidade"]))

    valor_bruto = _q(preco * quantidade)
    memoria = [f"{quantidade} x {preco} = {valor_bruto} (valor bruto)"]

    adicional_noturno = Decimal("0.00")
    if apontamento.get("turno") == "N":
        adicional_noturno = _q(valor_bruto * ADICIONAL_TURNO_NOTURNO)
        memoria.append(f"adicional turno noturno 20% sobre o bruto = {adicional_noturno}")

    adicional_acesso = Decimal("0.00")
    if apontamento.get("acesso") == "corda":
        adicional_acesso = _q(valor_bruto * ADICIONAL_ACESSO_CORDA)
        memoria.append(f"adicional acesso por corda 35% sobre o bruto = {adicional_acesso}")

    valor_liquido = _q(valor_bruto + adicional_noturno + adicional_acesso)
    memoria.append(f"valor liquido = {valor_liquido}")

    retencao = Decimal("0.00")
    if valor_liquido > LIMITE_RETENCAO:
        retencao = _q(valor_liquido * ALIQUOTA_RETENCAO)
        memoria.append(f"retencao 5% (liquido acima de {LIMITE_RETENCAO}) = {retencao}")
    else:
        memoria.append(f"sem retencao (liquido nao passou de {LIMITE_RETENCAO})")

    valor_a_pagar = _q(valor_liquido - retencao)

    # PENDÊNCIA CRÍTICA (acordada em 25/06/2026, não implementada):
    # apontamento com status_qa == "reprovado" deve sofrer GLOSA de 100% -
    # valor_a_pagar = 0,00 mantendo o registro e a memória para reapresentação
    # depois do reensaio. Hoje o status_qa é apenas gravado e IGNORADO no cálculo,
    # ou seja: medição reprovada continua saindo com valor cheio no boletim.
    # Não implementar sem antes confirmar com a coordenação se a glosa é 100%
    # ou apenas do adicional.

    memoria.append(f"valor a pagar = {valor_a_pagar}")

    return {
        "valor_bruto": str(valor_bruto),
        "adicional_noturno": str(adicional_noturno),
        "adicional_acesso": str(adicional_acesso),
        "valor_liquido": str(valor_liquido),
        "retencao": str(retencao),
        "valor_a_pagar": str(valor_a_pagar),
        "memoria": memoria,
    }
