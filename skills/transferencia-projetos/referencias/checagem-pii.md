# Checagem de PII e segredos

**Alvo: a pasta de staging INTEIRA** (`projeto/` + `_handoff/` + `CLAUDE.md` + `manifest.json`), como **ÚLTIMO passo antes da compactação**. O conteúdo gerado pela própria skill (destilação, entrevista) é o vetor mais provável de vazamento de credencial citada em conversa — por isso o scan cobre tudo, não só o projeto de origem.

Atalho Windows: `scripts/checar-pii.ps1 -Path <staging>`. Sem script: varra com Grep usando os padrões abaixo, arquivo por arquivo de texto.

## Padrões de detecção

### Segredos (tolerância ZERO — nunca entram no pacote)

| Padrão | Regex de referência |
|---|---|
| Chave de API genérica | `\b(sk|pk)-[A-Za-z0-9_\-]{16,}` |
| GitHub token | `\bgh[pousr]_[A-Za-z0-9]{20,}` |
| AWS access key | `\bAKIA[0-9A-Z]{16}\b` |
| Slack token | `\bxox[baprs]-[A-Za-z0-9\-]{10,}` |
| JWT | `\beyJ[A-Za-z0-9_\-]{10,}\.[A-Za-z0-9_\-]{10,}\.` |
| Chave privada | `-----BEGIN [A-Z ]*PRIVATE KEY-----` |
| Senha/segredo em atribuição | `(?i)(senha|password|passwd|pwd|secret|api[_\-]?key|apitoken|access[_\-]?token|client[_\-]?secret)\s*[:=]\s*[^\s'"]{3,}` — **sem `\b` inicial de propósito**: `DB_PASSWORD=` não casaria, pois `_` é caractere de palavra (ver lição 01) |
| Connection string com credencial | `(?i)(Server|Data Source|Host)=.*;(.*)(Password|Pwd)=[^;]+` |
| Bearer em header | `(?i)Authorization:\s*Bearer\s+\S{15,}` |

**Ação:** remover o arquivo da staging OU substituir o valor por `<credencial: obter com o dono/TI>` + item na lista de acessos do `como-rodar.md`. Re-rodar o scan. O pacote só compacta com **0 achados de segredo**.

### Dados pessoais (fluxo de decisão com o exportador)

| Padrão | Regex de referência | Observação |
|---|---|---|
| CPF | `\b\d{3}\.?\d{3}\.?\d{3}-?\d{2}\b` | Valide dígito verificador quando possível para reduzir falso positivo |
| CNPJ | `\b\d{2}\.?\d{3}\.?\d{3}/?\d{4}-?\d{2}\b` | Menos sensível que CPF, mas registre |
| E-mail em coluna | alerta se: > 10 distintos **ou** ≥ 10 ocorrências **ou** arquivo tabular (`.csv`/`.tsv`/`.txt`) com ≥ 3 ocorrências | 1-2 e-mails de contato num README ≠ base de dados. Contar só distintos não basta: o **mesmo** e-mail repetido em 11 linhas de CSV é coluna de dado pessoal (gap achado na eval) |
| Telefone BR | `\b\(?\d{2}\)?\s?9?\d{4}-?\d{4}\b` | Alto falso positivo — avalie contexto |
| Salário/remuneração | `R\$\s?[\d.,]+` na mesma linha de `(?i)(sal[aá]rio|remunera|venciment|holerite)` | Dado sensível (LGPD) |
| Matrícula + nome juntos | listas com padrão `\b\d{4,8}\b` + nomes próprios em coluna | Sinal de extração de sistema |

**Fluxo por achado de PII:**
1. Mostre ao exportador: arquivo, linha, tipo de dado, trecho **mascarado** (nunca ecoe o dado completo).
2. Pergunte: **incluir** (por quê é necessário ao receptor?) / **anonimizar** (matrícula→ID interno, nome→iniciais, CPF→remover) / **excluir** o arquivo.
3. Padrão na dúvida: **minimizar** (anonimizar ou excluir).
4. Re-rode o scan após as edições.

## Ramo especial: transcripts brutos (se o exportador pediu para incluí-los)

1. Scan obrigatório sobre cada `.jsonl` ANTES de copiá-lo para a staging.
2. Segredo em transcript: **recusar o arquivo** (ou criar cópia anonimizada e re-escanear até limpar).
3. PII em transcript: fluxo de decisão acima.
4. Registrar `transcripts_brutos_incluidos: true` no manifest.

## Registro no manifest

```json
"pii": {
  "achados": <total de achados do último scan completo>,
  "resolvidos": "<resumo: N segredos substituídos por placeholder, M CPFs anonimizados, ...>",
  "aviso": "<'sem dados pessoais' | 'contém dados pessoais minimizados: <quais>' — o receptor lê isto>"
}
```

## Como ler o código de saída do `checar-pii.ps1`

| Saída | Significado | O que fazer |
|---|---|---|
| **2** | Segredo encontrado | **Bloqueio absoluto.** Substitua por placeholder e re-rode. Não existe pacote com segredo. |
| **1** | PII a decidir **e/ou** arquivos não inspecionados | **Ponto de decisão, não bloqueio.** Resolva a PII pelo fluxo acima; para os não inspecionados, veja abaixo. |
| **0** | Nada encontrado **e** todos os arquivos inspecionados | Pode compactar. |

### Arquivos não inspecionados

O scan lê texto. Ele **declara** — nunca descarta em silêncio — os arquivos que não conseguiu inspecionar:

- **Binário** (`.xlsx`, `.pbix`, `.pdf`, imagem): em projeto de BI ou Excel isso é o normal e **nunca vai zerar**. Não fique em loop: abra o arquivo na ferramenta nativa, confira o conteúdo, e registre no `manifest.json` (`pii.aviso`) que o binário foi conferido manualmente — ou que não foi, se não foi.
- **Texto acima do limite de tamanho** (default 20 MB): isto **merece atenção real**, porque extração grande é justamente onde PII mora. Re-rode com `-MaxFileSizeMB` maior para inspecionar de verdade, ou decida excluir o arquivo do pacote. Não trate como se fosse binário.

Um scan que diga "LIMPO" sem ter lido tudo é pior que scan nenhum: o ausente você desconfia, o falso você acredita.

## Limitações honestas (declare, não esconda)

- Scan por padrão tem **falsos negativos** (segredo em formato exótico passa). Por isso as exclusões estruturais (`.env`, `*.key`...) vêm ANTES e são independentes do scan — defesa em profundidade.
- Nome próprio solto não é detectável por regex — a minimização de nomes depende da revisão do exportador no passo do dossiê.
- O scan **não abre binário**. Em projeto de BI/Excel, a conferência do binário é manual e o dossiê deve dizer se foi feita.
