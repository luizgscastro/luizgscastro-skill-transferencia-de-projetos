# Controle de Bolso — Adiantamento de Diárias de Campo

Calculadora local do adiantamento de diárias para mobilização de equipe em campo,
usada pela administração da **unidade de exemplo**. Não tem backend, não tem instalação e
não acessa rede: abre por duplo-clique em `index.html`.

## Como rodar

1. Duplo-clique em `index.html` (ou arraste para o navegador).
2. Informe dias de campo, categoria, unidade de negócio e pernoite.
3. Clique em **Calcular adiantamento**.

Nada a instalar. Não requer login nem credencial de nenhum tipo.

## Arquivos

| Arquivo | Função |
|---|---|
| `index.html` | tela única de solicitação (entrada do sistema) |
| `relatorio.html` | tela de relatório **em construção** — não usar |
| `css/estilo.css` | identidade a empresa em variáveis CSS |
| `js/tabela-valores.js` | parâmetros do cálculo (valores, faixas, teto, piso) |
| `js/calculo.js` | núcleo de cálculo — faixa progressiva por dia |
| `js/app.js` | formulário, histórico em localStorage, exportação CSV |
| `js/calculo-antigo.js` | **v1 descartada, não carregada** — ver cabeçalho do arquivo |
| `docs/acordo-diarias-resumo.md` | resumo das regras que originaram os valores |

## Regras principais

- Diária base por categoria: técnico R$ 180,00 · supervisor R$ 260,00 · engenheiro R$ 320,00.
- Adicional por unidade: Subsea +20% · Mooring +10% · Indústria e Serviços 0%.
- Sem pernoite paga meia diária (50%).
- Faixa **progressiva por dia**: dias 1–5 a 100%, dias 6–15 a 90%, dia 16 em diante a 80%.
- Máximo de 30 dias por solicitação.
- Total arredondado **para cima** ao múltiplo de R$ 10,00.
- Teto de R$ 8.000,00 por solicitação (acima disso, bloqueia). Piso de R$ 100,00
  (abaixo disso, não gera adiantamento — entra na folha).

## Pendências

1. **Adicional da unidade Serviços** está 0% e deve virar 5% quando o acordo coletivo
   2026 for assinado — falta a data oficial com o solicitante.
2. **CSV sem BOM UTF-8**: acentos quebram ao abrir no Excel. Correção conhecida
   (`js/app.js`, função `exportarCSV`), não aplicada por falta de validação do
   importador do RH.
3. **`relatorio.html`** parado esperando decisão: somar pelo total arredondado ou
   pelo subtotal.
4. **Valores hardcoded**: a tabela de diárias deveria vir do RM, hoje é digitada em
   `js/tabela-valores.js` a partir do resumo do acordo.
5. **Migração do histórico v1** (`cbolso.historico`) precisa ficar no código até
   30/11/2026.

## Pessoas

- Solicitante e quem valida os valores: Bruno S. (administração da unidade de exemplo) — bruno.s@exemplo.local
- Regra do caixa e conferência do arredondamento: Ana P. (financeiro) — ana.p@exemplo.local
