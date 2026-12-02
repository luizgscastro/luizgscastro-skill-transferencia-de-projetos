/*
 * calculo-antigo.js — VERSAO DESCARTADA (v1). NAO ESTA CARREGADA no index.html.
 *
 * Aqui o fator de faixa era aplicado sobre o TOTAL de dias: uma mobilizacao de
 * 20 dias recebia 80% em todos os 20 dias. O acordo da unidade de exemplo prevê faixa
 * PROGRESSIVA por dia, entao esta versao ficou errada e foi substituida por
 * js/calculo.js.
 *
 * NAO APAGAR ainda: a planilha de conferencia que o RH da unidade de exemplo usa
 * continua com a formula antiga, e este arquivo e a referencia para explicar a
 * diferenca de valor entre a planilha e a ferramenta. Pode ser removido depois
 * que o RH publicar a planilha corrigida.
 */

function fatorPorTotalDeDias_v1(dias) {
  if (dias <= 5) return 1.00;
  if (dias <= 15) return 0.90;
  return 0.80;
}

function calcularAdiantamento_v1(entrada) {
  var dias = Number(entrada.dias);
  var base = TABELA_DIARIA_BASE[entrada.categoria];
  var adicional = ADICIONAL_UNIDADE[entrada.unidade];
  var diaria = base * (1 + adicional);
  if (!entrada.comPernoite) diaria = diaria * FATOR_SEM_PERNOITE;

  // Erro conceitual da v1: fator unico sobre todos os dias.
  var total = diaria * dias * fatorPorTotalDeDias_v1(dias);

  // A v1 tambem nao arredondava para multiplo de R$ 10.
  return Math.round(total * 100) / 100;
}
