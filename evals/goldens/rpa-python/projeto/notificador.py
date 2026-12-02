"""Notificacao por e-mail (SMTP interno).

Assuntos padronizados - a Controladoria tem regra de caixa de entrada em cima
deles, nao mudar sem avisar:
    [RPA Alfa] Conciliacao <dd/mm/aaaa> - <n> notas
    [RPA Alfa] SEM MOVIMENTO <dd/mm/aaaa>
    [RPA Alfa] FALHA <dd/mm/aaaa>

Em --dry-run nada e enviado: o e-mail e apenas impresso no log.
A credencial da conta de servico vem de RPA_SMTP_CRED (ambiente do usuario de
servico). Nunca gravar credencial neste repositorio.
"""

import logging
import smtplib
from email.message import EmailMessage

log = logging.getLogger("rpa-alfa.notificador")

REMETENTE = "rpa.alfa@exemplo.local"


def _montar_corpo(resultado, caminho_saida):
    d = resultado.descartes
    return (
        f"Conciliacao de NF de servico - unidade de exemplo\r\n"
        f"Data de referencia: {resultado.data_referencia.strftime('%d/%m/%Y')}\r\n\r\n"
        f"Notas validas: {resultado.qtd_validas}\r\n"
        f"Centros de custo na saida: {len(resultado.grupos)}\r\n"
        f"Valor bruto: {resultado.total_bruto:.2f}\r\n"
        f"ISS retido: {resultado.total_iss:.2f}\r\n"
        f"Valor liquido: {resultado.total_liquido:.2f}\r\n\r\n"
        f"Descartadas: {resultado.qtd_descartadas}\r\n"
        f"  - centro de custo em excecao: {len(d['centro_custo_excecao'])}\r\n"
        f"  - situacao diferente de AUTORIZADA: {len(d['situacao'])}\r\n"
        f"  - estorno (valor negativo, revisao manual): {len(d['estorno_valor_negativo'])}\r\n\r\n"
        f"Arquivo gerado: {caminho_saida}\r\n"
    )


def _enviar(cfg, assunto, corpo):
    if cfg.dry_run:
        log.info("[dry-run] e-mail NAO enviado. Assunto: %s", assunto)
        log.info("[dry-run] corpo:\r\n%s", corpo)
        return
    if not cfg.smtp_host:
        raise RuntimeError("RPA_SMTP_HOST nao configurado no ambiente do usuario de servico")

    msg = EmailMessage()
    msg["From"] = REMETENTE
    msg["To"] = ", ".join(cfg.destinatarios)
    msg["Subject"] = assunto
    msg.set_content(corpo)

    with smtplib.SMTP(cfg.smtp_host, cfg.smtp_porta, timeout=30) as smtp:
        if cfg.smtp_usuario:
            smtp.starttls()
            smtp.login(cfg.smtp_usuario, cfg.smtp_cred)
        smtp.send_message(msg)
    log.info("e-mail enviado para %s", cfg.destinatarios)


def enviar(resultado, cfg, caminho_saida):
    ref = resultado.data_referencia.strftime("%d/%m/%Y")
    if resultado.sem_movimento:
        assunto = f"[RPA Alfa] SEM MOVIMENTO {ref}"
    else:
        assunto = f"[RPA Alfa] Conciliacao {ref} - {resultado.qtd_validas} notas"
    _enviar(cfg, assunto, _montar_corpo(resultado, caminho_saida))


def enviar_falha(cfg, motivo):
    ref = cfg.data_referencia.strftime("%d/%m/%Y")
    corpo = (
        f"O robo de conciliacao da unidade de exemplo falhou.\r\n"
        f"Data de referencia: {ref}\r\n"
        f"Motivo: {motivo}\r\n\r\n"
        f"Log da execucao na VM de RPA, pasta logs/ (retencao de 30 dias).\r\n"
    )
    try:
        _enviar(cfg, f"[RPA Alfa] FALHA {ref}", corpo)
    except Exception:
        log.exception("nao foi possivel enviar o e-mail de falha")
