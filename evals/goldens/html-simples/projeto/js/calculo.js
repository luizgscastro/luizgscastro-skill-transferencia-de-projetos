/*
 * calculo.js — nucleo de calculo do adiantamento de diarias de campo.
 * Sem dependencia externa. Depende apenas de js/tabela-valores.js.
 */

// Arredondamento para 2 casas, meio para cima (R$ 0,005 sobe).
function round2(valor) {
  return Math.round((valor + Number.EPSILON) * 100) / 100;
}

// Arredonda para cima ao multiplo informado (usado no total: notas de R$ 10).
function arredondaParaMultiploAcima(valor, multiplo) {
  return round2(Math.ceil(round2(valor) / multiplo) * multiplo);
}

// Fator progressivo do dia N.
function fatorDoDia(dia) {
  for (var i = 0; i < FAIXAS_DIAS.length; i++) {
    if (dia <= FAIXAS_DIAS[i].ate) return FAIXAS_DIAS[i].fator;
  }
  return FAIXAS_DIAS[FAIXAS_DIAS.length - 1].fator;
}

// Diaria cheia do profissional: base da categoria + adicional da unidade,
// com meia diaria quando nao ha pernoite.
function valorDiariaCheia(categoria, unidade, comPernoite) {
  var base = TABELA_DIARIA_BASE[categoria];
  if (base === undefined) throw new Error('Categoria desconhecida: ' + categoria);
  var adicional = ADICIONAL_UNIDADE[unidade];
  if (adicional === undefined) throw new Error('Unidade desconhecida: ' + unidade);

  var valor = base * (1 + adicional);
  if (!comPernoite) valor = valor * FATOR_SEM_PERNOITE;
  return round2(valor);
}

/*
 * calcularAdiantamento({ dias, categoria, unidade, comPernoite })
 *
 * Retorna:
 * {
 *   status: 'ok' | 'invalido' | 'abaixo-do-piso' | 'acima-do-teto',
 *   mensagem, diariaCheia, subtotal, total, faixas: [{rotulo, dias, valorDia, valor}]
 * }
 *
 * O subtotal soma dia a dia aplicando o fator da faixa daquele dia (progressivo).
 * O total e o subtotal arredondado para cima ao multiplo de R$ 10.
 */
function calcularAdiantamento(entrada) {
  var dias = Number(entrada.dias);

  if (!Number.isInteger(dias) || dias < 1) {
    return {
      status: 'invalido',
      mensagem: 'Informe um numero inteiro de dias, a partir de 1.',
      subtotal: 0, total: 0, faixas: []
    };
  }
  if (dias > MAX_DIAS) {
    return {
      status: 'invalido',
      mensagem: 'Maximo de ' + MAX_DIAS + ' dias por solicitacao. Divida a mobilizacao.',
      subtotal: 0, total: 0, faixas: []
    };
  }

  var diariaCheia = valorDiariaCheia(entrada.categoria, entrada.unidade, entrada.comPernoite);

  var acumulado = {};
  var subtotal = 0;

  for (var dia = 1; dia <= dias; dia++) {
    var fator = fatorDoDia(dia);
    var valorDoDia = round2(diariaCheia * fator);
    subtotal = round2(subtotal + valorDoDia);

    var chave = String(fator);
    if (!acumulado[chave]) {
      acumulado[chave] = { fator: fator, dias: 0, valorDia: valorDoDia, valor: 0 };
    }
    acumulado[chave].dias += 1;
    acumulado[chave].valor = round2(acumulado[chave].valor + valorDoDia);
  }

  var faixas = FAIXAS_DIAS
    .map(function (faixa) {
      var item = acumulado[String(faixa.fator)];
      if (!item) return null;
      return {
        rotulo: faixa.rotulo,
        fator: faixa.fator,
        dias: item.dias,
        valorDia: item.valorDia,
        valor: item.valor
      };
    })
    .filter(function (x) { return x !== null; });

  var total = arredondaParaMultiploAcima(subtotal, MULTIPLO_ARREDONDAMENTO);

  if (total > TETO_ADIANTAMENTO) {
    return {
      status: 'acima-do-teto',
      mensagem: 'Total de ' + formatarBRL(total) + ' acima do teto de ' +
        formatarBRL(TETO_ADIANTAMENTO) + ' por solicitacao. Abra duas solicitacoes menores.',
      diariaCheia: diariaCheia, subtotal: subtotal, total: total, faixas: faixas
    };
  }

  if (total < PISO_ADIANTAMENTO) {
    return {
      status: 'abaixo-do-piso',
      mensagem: 'Total de ' + formatarBRL(total) + ' abaixo do piso de ' +
        formatarBRL(PISO_ADIANTAMENTO) + '. Nao se gera adiantamento: entra na folha.',
      diariaCheia: diariaCheia, subtotal: subtotal, total: total, faixas: faixas
    };
  }

  return {
    status: 'ok',
    mensagem: 'Adiantamento liberado.',
    diariaCheia: diariaCheia, subtotal: subtotal, total: total, faixas: faixas
  };
}

// Formatacao pt-BR sem depender de Intl (a estacao de campo roda navegador antigo).
function formatarBRL(valor) {
  var partes = Number(valor).toFixed(2).split('.');
  var inteiro = partes[0].replace(/\B(?=(\d{3})+(?!\d))/g, '.');
  return 'R$ ' + inteiro + ',' + partes[1];
}
