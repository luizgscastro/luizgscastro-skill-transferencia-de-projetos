"""Orquestrador do Robo de Conciliacao de NF de Servico - unidade de exemplo.

Ordem de execucao (nao mudar sem ler docs/notas-operacao.md):
    1. config.carregar()          -> parametros e data de referencia (D-1)
    2. leitor_planilha.aguardar() -> espera o export do sistema Gama cair no share
    3. leitor_planilha.ler()      -> le e normaliza as linhas
    4. regras.aplicar()           -> filtra, calcula ISS e agrupa por centro de custo
    5. gerador_saida.gerar()      -> escreve o CSV que o integrador do ERP consome
    6. notificador.enviar()       -> e-mail de resultado (ou de SEM MOVIMENTO)

Codigos de saida (o agendador do Windows usa isto para alertar):
    0 = ok
    2 = arquivo de entrada nao chegou na janela
    3 = erro ao aplicar as regras / gerar a saida
    4 = saida gerada mas notificacao falhou (NAO reprocessar: o CSV ja esta no share)
"""

import argparse
import logging
import sys

import config
import gerador_saida
import leitor_planilha
import notificador
import regras

log = logging.getLogger("rpa-alfa")


def parse_args(argv=None):
    p = argparse.ArgumentParser(description="Robo de conciliacao de NF de servico - Alfa")
    p.add_argument(
        "--dry-run",
        action="store_true",
        help="Nao envia e-mail e escreve a saida em dados/saida-teste/. Use sempre na primeira execucao.",
    )
    p.add_argument(
        "--entrada",
        default=None,
        help="Caminho de um CSV de entrada (pula a espera do share). Aceita payloads/exemplo_entrada_anonimizado.csv.",
    )
    p.add_argument(
        "--data-ref",
        default=None,
        help="Data de referencia AAAA-MM-DD. Se omitida, usa D-1 (ver config.data_referencia).",
    )
    return p.parse_args(argv)


def main(argv=None):
    args = parse_args(argv)
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s %(levelname)s %(message)s",
        stream=sys.stdout,
    )

    cfg = config.carregar(data_ref=args.data_ref, dry_run=args.dry_run)
    log.info("data de referencia = %s | dry_run = %s", cfg.data_referencia, cfg.dry_run)

    # 2 + 3 - entrada
    if args.entrada:
        log.info("entrada informada na linha de comando: %s", args.entrada)
        linhas = leitor_planilha.ler_csv(args.entrada)
    else:
        caminho = leitor_planilha.aguardar_arquivo(cfg)
        if caminho is None:
            log.error(
                "export do Gama nao chegou em %s apos %s tentativas - saindo com codigo 2",
                cfg.pasta_entrada,
                cfg.tentativas_espera,
            )
            notificador.enviar_falha(cfg, "Arquivo de entrada nao chegou na janela de execucao.")
            return 2
        linhas = leitor_planilha.ler_xlsx(caminho)

    linhas = leitor_planilha.normalizar(linhas)
    log.info("linhas lidas: %s", len(linhas))

    # 4 + 5 - regras e saida
    try:
        resultado = regras.aplicar(linhas, cfg)
        log.info(
            "notas validas: %s | descartadas: %s (centro de custo=%s, situacao=%s, estorno=%s)",
            resultado.qtd_validas,
            resultado.qtd_descartadas,
            len(resultado.descartes["centro_custo_excecao"]),
            len(resultado.descartes["situacao"]),
            len(resultado.descartes["estorno_valor_negativo"]),
        )
        caminho_saida = gerador_saida.gerar(resultado, cfg)
        log.info("saida gerada: %s", caminho_saida)
    except Exception:
        log.exception("falha ao aplicar regras ou gerar saida - saindo com codigo 3")
        notificador.enviar_falha(cfg, "Falha ao aplicar regras / gerar saida. Ver log.")
        return 3

    # 6 - notificacao
    try:
        notificador.enviar(resultado, cfg, caminho_saida)
    except Exception:
        log.exception("saida OK mas notificacao falhou - saindo com codigo 4 (NAO reprocessar)")
        return 4

    return 0


if __name__ == "__main__":
    sys.exit(main())
