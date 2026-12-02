/* legado/calculo.js — NÃO APAGAR. NÃO IMPORTAR.
 *
 * Cálculo antigo, feito no front, da primeira versão da tela (maio/2026).
 * Foi substituído por api/calculo.py quando o cálculo migrou para o back.
 * Nenhum arquivo referencia este arquivo — ele não é carregado pelo index.html.
 *
 * Está aqui a pedido da auditoria interna (governança) para conferência dupla
 * dos boletins até o fechamento de agosto/2026: enquanto a comparação mês a mês
 * não fechar, o arquivo fica. Depois disso pode ser removido.
 *
 * ATENÇÃO: as regras aqui estão DESATUALIZADAS de propósito — este código não
 * conhece o adicional de acesso por corda (35%) nem a retenção de 5%. Se alguém
 * usar isto como referência de regra de negócio, vai calcular errado.
 */

function calculaValorAntigo(precoUnitario, quantidade, turno) {
  let valor = precoUnitario * quantidade;
  if (turno === "N") {
    valor = valor * 1.2; // adicional noturno de 20%
  }
  return Math.round(valor * 100) / 100;
}

// eslint-disable-next-line no-unused-vars
const LEGADO = { calculaValorAntigo };
