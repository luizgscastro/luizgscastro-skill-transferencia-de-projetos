/* app.js — front do Boletim de Medição (unidade de exemplo)
 *
 * DIVISÃO DE RESPONSABILIDADE (decisão fechada com o solicitante, ver histórico):
 *   - Front  = VALIDAÇÃO do formulário. Nunca calcula valor.
 *   - Back   = CÁLCULO (api/calculo.py). Única fonte de verdade do valor a pagar.
 * O campo "Valor a pagar" só sai de "—" depois da resposta da API.
 */

const API = ""; // mesma origem: o Flask serve este HTML (evita CORS). Ver histórico.
const PERIODO_FECHA_DIA = 20;      // período de medição fecha dia 20
const QUANTIDADE_MAXIMA = 9999;    // limite contratual por apontamento
const RE_CODIGO = /^ALF-\d{4}$/;   // códigos da unidade de exemplo
const OBS_MAX = 200;

let CODIGOS_VALIDOS = [];

/* ---------------------------------------------------------------- validação */

/** Regras de validação do apontamento. Retorna array de mensagens (vazio = ok). */
function validar(dados, hoje = new Date()) {
  const erros = [];

  // 1. Código do serviço: formato ALF-#### e existir na tabela vigente.
  if (!RE_CODIGO.test(dados.codigo)) {
    erros.push("Código do serviço deve seguir o formato ALF-#### (ex.: ALF-1042).");
  } else if (CODIGOS_VALIDOS.length && !CODIGOS_VALIDOS.includes(dados.codigo)) {
    erros.push(`Código ${dados.codigo} não consta da tabela de preços vigente.`);
  }

  // 2. Quantidade: número > 0, <= 9999, no máximo 2 decimais.
  const qtd = Number(String(dados.quantidade).replace(",", "."));
  if (!Number.isFinite(qtd) || qtd <= 0) {
    erros.push("Quantidade deve ser um número maior que zero.");
  } else if (qtd > QUANTIDADE_MAXIMA) {
    erros.push(`Quantidade acima do limite contratual de ${QUANTIDADE_MAXIMA} por apontamento.`);
  } else if (!/^\d+([.,]\d{1,2})?$/.test(String(dados.quantidade).trim())) {
    erros.push("Quantidade aceita no máximo 2 casas decimais.");
  }

  // 3. Data da medição: obrigatória, não futura e dentro do período aberto.
  if (!dados.data_medicao) {
    erros.push("Informe a data da medição.");
  } else {
    const data = new Date(dados.data_medicao + "T00:00:00");
    if (data > hoje) {
      erros.push("Data da medição não pode ser futura.");
    } else if (data < inicioDoPeriodoAberto(hoje)) {
      erros.push(
        "Data pertence a período já fechado. O período aberto começa no dia " +
        (PERIODO_FECHA_DIA + 1) + " do mês anterior. Lançamento retroativo exige " +
        "autorização da coordenação da unidade de exemplo."
      );
    }
  }

  // 4. Turno obrigatório (define o adicional noturno calculado pela API).
  if (dados.turno !== "D" && dados.turno !== "N") {
    erros.push("Selecione o turno (Diurno ou Noturno).");
  }

  // 5. Observação obrigatória quando o acesso é por corda (exigência de HSE).
  if (dados.acesso === "corda" && dados.observacao.trim().length < 10) {
    erros.push("Acesso por corda exige observação com no mínimo 10 caracteres (permissão de trabalho / HSE).");
  }

  // 6. Observação limitada a 200 caracteres (limite da coluna no banco).
  if (dados.observacao.length > OBS_MAX) {
    erros.push(`Observação passou de ${OBS_MAX} caracteres.`);
  }

  return erros;
}

/** Primeiro dia do período de medição aberto: dia 21 do mês anterior. */
function inicioDoPeriodoAberto(hoje) {
  const d = new Date(hoje.getFullYear(), hoje.getMonth(), PERIODO_FECHA_DIA + 1);
  if (hoje.getDate() > PERIODO_FECHA_DIA) return d;                 // período corrente
  return new Date(hoje.getFullYear(), hoje.getMonth() - 1, PERIODO_FECHA_DIA + 1);
}

/* ------------------------------------------------------------------ formato */

const brl = (v) =>
  v === null || v === undefined ? "—"
    : Number(v).toLocaleString("pt-BR", { style: "currency", currency: "BRL" });

/* --------------------------------------------------------------------- rede */

async function carregarTabela() {
  const r = await fetch(`${API}/api/tabela`);
  const dados = await r.json();
  CODIGOS_VALIDOS = dados.itens.map((i) => i.codigo);
  document.getElementById("vigencia").textContent =
    `Tabela ${dados.versao} — vigência ${dados.vigencia_inicio} a ${dados.vigencia_fim}. ` +
    `Atualizada manualmente (arquivo api/tabela_precos.json).`;
  const tb = document.querySelector("#tabela-precos tbody");
  tb.innerHTML = dados.itens
    .map((i) => `<tr><td>${i.codigo}</td><td>${i.descricao}</td><td>${i.unidade}</td><td>${brl(i.preco_unitario)}</td></tr>`)
    .join("");
}

async function carregarMedicoes() {
  const r = await fetch(`${API}/api/medicoes`);
  const dados = await r.json();
  const tb = document.querySelector("#tabela-medicoes tbody");
  tb.innerHTML = dados.itens
    .map((m) => `<tr class="${m.status_qa}"><td>${m.data_medicao}</td><td>${m.codigo}</td>` +
                `<td>${m.quantidade}</td><td>${m.turno}</td><td>${m.acesso}</td>` +
                `<td>${m.status_qa}</td><td>${brl(m.valor_a_pagar)}</td></tr>`)
    .join("");
}

function pintarMemoria(resp) {
  const campos = ["valor_bruto", "adicional_noturno", "adicional_acesso", "valor_liquido", "retencao", "valor_a_pagar"];
  campos.forEach((c) => {
    document.querySelector(`[data-campo="${c}"]`).textContent = brl(resp[c]);
  });
  document.getElementById("trilha").innerHTML =
    (resp.memoria || []).map((l) => `<li>${l}</li>`).join("");
}

/* ------------------------------------------------------------------- eventos */

document.getElementById("observacao").addEventListener("input", (e) => {
  document.getElementById("contador-obs").textContent = e.target.value.length;
});

document.getElementById("form-medicao").addEventListener("submit", async (e) => {
  e.preventDefault();
  const f = e.target;
  const dados = {
    codigo: f.codigo.value.trim().toUpperCase(),
    quantidade: f.quantidade.value.trim(),
    data_medicao: f.data_medicao.value,
    turno: f.turno.value,
    acesso: f.acesso.value,
    status_qa: f.status_qa.value,
    observacao: f.observacao.value,
  };

  const erros = validar(dados);
  const painel = document.getElementById("erros");
  if (erros.length) {
    painel.hidden = false;
    painel.innerHTML = erros.map((m) => `<li>${m}</li>`).join("");
    return;
  }
  painel.hidden = true;

  dados.quantidade = Number(dados.quantidade.replace(",", "."));
  const r = await fetch(`${API}/api/medicoes`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(dados),
  });
  const resp = await r.json();
  if (!r.ok) {
    painel.hidden = false;
    painel.innerHTML = `<li>API recusou o lançamento: ${resp.erro}</li>`;
    return;
  }
  pintarMemoria(resp);
  await carregarMedicoes();
});

// TODO(pendência): habilitar quando POST /api/fechamento existir de fato.
document.getElementById("btn-fechamento").addEventListener("click", () => {
  alert("Fechamento de período ainda não implementado no back.");
});

carregarTabela().then(carregarMedicoes);
