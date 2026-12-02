/*
 * tabela-valores.js — parametros do calculo de adiantamento de diarias de campo.
 *
 * Estes valores estao EMBUTIDOS no JS de proposito: a ferramenta e aberta por
 * duplo-clique (file://), e nesse contexto o fetch() de um parametros.json e
 * bloqueado pela politica de origem do navegador. Ver docs/acordo-diarias-resumo.md.
 *
 * Fonte dos valores: resumo do acordo de diarias da unidade de exemplo (vigencia 2026).
 * Enquanto a integracao com o RM nao existir, alterar valor aqui exige conferir
 * o resumo em docs/ e avisar o solicitante.
 */

// Valor da diaria cheia por categoria profissional (R$/dia, com pernoite).
const TABELA_DIARIA_BASE = {
  tecnico: 180.00,
  supervisor: 260.00,
  engenheiro: 320.00
};

// Adicional por unidade de negocio, aplicado sobre a diaria base.
// servicos esta em 0 hoje; ver pendencia sobre o acordo coletivo 2026.
const ADICIONAL_UNIDADE = {
  subsea: 0.20,
  industria: 0.00,
  servicos: 0.00,
  mooring: 0.10
};

// Faixas PROGRESSIVAS por dia. O fator vale para o dia em que o contador cai,
// nao para o total da solicitacao. Dia 1..5 = 100%, 6..15 = 90%, 16+ = 80%.
const FAIXAS_DIAS = [
  { ate: 5, fator: 1.00, rotulo: 'dias 1 a 5' },
  { ate: 15, fator: 0.90, rotulo: 'dias 6 a 15' },
  { ate: Infinity, fator: 0.80, rotulo: 'dias 16 em diante' }
];

// Mobilizacao sem pernoite paga meia diaria.
const FATOR_SEM_PERNOITE = 0.50;

// Teto por solicitacao. Acima disso o adiantamento nao e gerado: o solicitante
// precisa abrir duas solicitacoes menores.
const TETO_ADIANTAMENTO = 8000.00;

// Piso: abaixo deste valor nao se gera adiantamento em dinheiro (entra na folha).
const PISO_ADIANTAMENTO = 100.00;

// Limite de dias por solicitacao.
const MAX_DIAS = 30;

// O caixa da unidade de exemplo entrega apenas notas de R$ 10 e R$ 50, por isso o
// total final e arredondado PARA CIMA ao multiplo de R$ 10.
const MULTIPLO_ARREDONDAMENTO = 10.00;
