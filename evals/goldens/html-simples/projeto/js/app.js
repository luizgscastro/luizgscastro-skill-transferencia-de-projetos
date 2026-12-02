/*
 * app.js — ligacao entre o formulario e o nucleo de calculo.
 * Persistencia local em localStorage. Nenhuma chamada de rede.
 */

var CBOLSO_VERSAO = '2.3.0';

// Chave atual. A v1 gravava em 'cbolso.historico' com outro formato de registro.
var CHAVE_ATUAL = 'cbolso.v2.solicitacoes';
var CHAVE_LEGADA = 'cbolso.historico';

// Migracao dos registros da v1. Manter ate 30/11/2026: varios supervisores de
// campo ainda tem historico v1 gravado no navegador da estacao deles e perdem o
// registro do mes se a migracao sair antes do fechamento.
function migrarHistoricoV1() {
  var legado = localStorage.getItem(CHAVE_LEGADA);
  if (!legado) return 0;

  var atuais = carregarSolicitacoes();
  var convertidos = 0;

  try {
    JSON.parse(legado).forEach(function (item) {
      atuais.push({
        data: item.data || item.dt || '',
        dias: Number(item.dias || 0),
        categoria: item.categoria || 'tecnico',
        unidade: item.unidade || 'industria',
        comPernoite: item.pernoite !== false,
        total: Number(item.valor || item.total || 0),
        origem: 'migrado-v1'
      });
      convertidos++;
    });
  } catch (e) {
    console.warn('Historico v1 ilegivel, mantido intacto:', e.message);
    return 0;
  }

  localStorage.setItem(CHAVE_ATUAL, JSON.stringify(atuais));
  return convertidos;
}

function carregarSolicitacoes() {
  try {
    return JSON.parse(localStorage.getItem(CHAVE_ATUAL) || '[]');
  } catch (e) {
    return [];
  }
}

function salvarSolicitacao(registro) {
  var lista = carregarSolicitacoes();
  lista.push(registro);
  localStorage.setItem(CHAVE_ATUAL, JSON.stringify(lista));
  renderizarHistorico();
}

function lerFormulario() {
  return {
    dias: document.getElementById('dias').value,
    categoria: document.getElementById('categoria').value,
    unidade: document.getElementById('unidade').value,
    comPernoite: document.getElementById('pernoite').value === 'sim'
  };
}

function calcular() {
  var entrada = lerFormulario();
  var r = calcularAdiantamento(entrada);
  var painel = document.getElementById('resultado');

  painel.className = 'resultado status-' + r.status;

  if (r.status === 'invalido') {
    painel.innerHTML = '<p class="aviso">' + r.mensagem + '</p>';
    return;
  }

  var linhas = r.faixas.map(function (f) {
    return '<tr><td>' + f.rotulo + '</td><td>' + f.dias + '</td><td>' +
      formatarBRL(f.valorDia) + '</td><td>' + formatarBRL(f.valor) + '</td></tr>';
  }).join('');

  painel.innerHTML =
    '<p class="diaria">Diaria cheia: <strong>' + formatarBRL(r.diariaCheia) + '</strong></p>' +
    '<table class="detalhe"><thead><tr><th>Faixa</th><th>Dias</th><th>Valor/dia</th><th>Subtotal</th></tr></thead>' +
    '<tbody>' + linhas + '</tbody></table>' +
    '<p class="subtotal">Subtotal: ' + formatarBRL(r.subtotal) + '</p>' +
    '<p class="total">Total a adiantar: <strong>' + formatarBRL(r.total) + '</strong></p>' +
    '<p class="aviso">' + r.mensagem + '</p>';

  if (r.status === 'ok') {
    salvarSolicitacao({
      data: new Date().toISOString().slice(0, 10),
      dias: Number(entrada.dias),
      categoria: entrada.categoria,
      unidade: entrada.unidade,
      comPernoite: entrada.comPernoite,
      total: r.total,
      origem: 'v2'
    });
  }
}

function renderizarHistorico() {
  var alvo = document.getElementById('historico');
  var lista = carregarSolicitacoes();
  if (!lista.length) {
    alvo.innerHTML = '<p class="vazio">Nenhuma solicitacao registrada nesta estacao.</p>';
    return;
  }
  alvo.innerHTML = '<ul>' + lista.slice(-10).reverse().map(function (s) {
    return '<li>' + s.data + ' — ' + s.dias + ' dia(s), ' + s.categoria + '/' +
      s.unidade + ' — <strong>' + formatarBRL(s.total) + '</strong></li>';
  }).join('') + '</ul>';
}

// PENDENCIA CONHECIDA: o CSV sai sem BOM UTF-8, entao o Excel abre "diarias"
// como "diÃ¡rias". Correcao = prefixar '﻿' no conteudo. Nao aplicado ainda
// porque ninguem validou se o importador do RH aceita o BOM.
function exportarCSV() {
  var lista = carregarSolicitacoes();
  var linhas = [['data', 'dias', 'categoria', 'unidade', 'com_pernoite', 'total']];
  lista.forEach(function (s) {
    linhas.push([s.data, s.dias, s.categoria, s.unidade, s.comPernoite ? 'sim' : 'nao',
      String(s.total).replace('.', ',')]);
  });
  var csv = linhas.map(function (l) { return l.join(';'); }).join('\r\n');
  var blob = new Blob([csv], { type: 'text/csv' });
  var a = document.createElement('a');
  a.href = URL.createObjectURL(blob);
  a.download = 'adiantamentos-diarias.csv';
  a.click();
}

function limparHistorico() {
  if (!confirm('Apagar o historico desta estacao? Nao ha como desfazer.')) return;
  localStorage.removeItem(CHAVE_ATUAL);
  renderizarHistorico();
}

document.addEventListener('DOMContentLoaded', function () {
  document.getElementById('btn-calcular').addEventListener('click', calcular);
  document.getElementById('btn-csv').addEventListener('click', exportarCSV);
  document.getElementById('btn-limpar').addEventListener('click', limparHistorico);
  document.getElementById('versao').textContent = 'v' + CBOLSO_VERSAO;

  var migrados = migrarHistoricoV1();
  if (migrados > 0) console.info('Migrados ' + migrados + ' registro(s) da v1.');

  renderizarHistorico();
});
