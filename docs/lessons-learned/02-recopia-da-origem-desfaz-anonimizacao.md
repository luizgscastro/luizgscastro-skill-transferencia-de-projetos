# Lição 02 — Compactar recopiando a origem desfaz a anonimização feita na staging

## Sintoma

O scan de PII fecha limpo na staging, o zip é gerado em seguida — e o dado pessoal **está dentro do pacote**. Nenhum erro em nenhuma etapa; cada passo isolado reporta sucesso:

```
RESUMO: 0 achado(s) de SEGREDO | 0 achado(s) de PII | 16 arquivo(s) varridos
LIMPO
...
=== VALIDACAO DO ZIP: ... 0 MB, 2 entradas ===
  Entradas com '\'         : 0  OK
  CLAUDE.md na raiz        : OK
```

E ao abrir a entrada do zip: `Fulano;111.444.777-35` — o CPF que havia sido substituído por `[REMOVIDO-LGPD]`.

## Contexto

`skills/transferencia-projetos/scripts/exportar-pacote.ps1`, passos 7 → 8 do `referencias/exportar.md`. O passo 7 corrige os achados de PII **na pasta de staging**; o passo 8 chama o mesmo script com `-ZipPath` para compactar.

## Causa-raiz

O script fazia duas coisas numa única invocação, sem separá-las: **montava a staging** (copiando `projeto/` da origem) **e** compactava. Chamá-lo de novo no passo 8 para compactar re-executava a cópia — sobrescrevendo os arquivos corrigidos com os originais da pasta de origem, que nunca foram anonimizados (e nem devem ser: a origem é o projeto de trabalho da pessoa, não se mexe nele).

O efeito é um controle de segurança que se auto-anula: quanto mais fielmente você segue a ordem documentada (corrigir e depois empacotar), mais garantido é o vazamento. E é silencioso — a validação do zip confere estrutura e portabilidade, não conteúdo.

## Fix

Um switch `-SomenteZip` que compacta a staging **como está**, com toda a montagem (enumeração, cópia do projeto, cópia da skill) dentro de um único `if (-not $SomenteZip) { ... }`:

```powershell
# TODA a montagem da staging fica dentro deste bloco. Com -SomenteZip nada aqui roda.
if (-not $SomenteZip) {
    ...enumeracao + copia do projeto + copia da skill...
}
```

O passo 8 do `exportar.md` passou a exigir `-SomenteZip`, e a mensagem final do modo normal instrui explicitamente a usá-lo.

**Atenção — a primeira tentativa de fix falhou e passaria como boa:** eu havia apenas adicionado a validação do parâmetro no início do script, sem envolver o bloco de cópia. O script aceitava `-SomenteZip`, imprimia a mensagem "compactando sem recopiar" e **recopiava de qualquer forma**. Só o teste com o CPF plantado revelou isso.

## Como evitar

- [ ] Script que monta e publica um artefato: **separar as fases** por parâmetro explícito ou por scripts distintos. "Idempotente" e "chamável de novo" não são a mesma coisa.
- [ ] Depois de aplicar correção de segurança sobre um artefato intermediário, **verificar o artefato final** — abrir o zip e conferir o conteúdo, não só a estrutura.
- [ ] Ao corrigir um bug, provar o fix com o caso que falhava (plantar o dado, gerar o pacote, ler de dentro do zip). Mensagem de log dizendo que o comportamento mudou não é evidência de que mudou.
- [ ] Testar também a regressão: o modo normal e o `-DryRun` continuam funcionando depois de embrulhar o bloco.

## Sinal de alerta

Qualquer fluxo em que o passo de "publicar/empacotar" recebe o **caminho da origem** como parâmetro depois de a correção ter sido aplicada em outro lugar. Se o script ainda sabe onde está o original, ele pode voltar a buscá-lo. Desconfie de sucesso reportado por etapas isoladas quando o que importa é a propriedade do resultado final.

## Referências

- `skills/transferencia-projetos/scripts/exportar-pacote.ps1` — switch `-SomenteZip` e o bloco `if (-not $SomenteZip)`
- `skills/transferencia-projetos/referencias/exportar.md` — passo 8, com a justificativa inline
- Lição correlata: [01](01-regex-boundary-nao-casa-prefixo-underscore.md) — o outro furo da mesma camada de proteção
- Descoberto por: agente exportador do golden `bi-dashboard` na Fase 4, que precisou contornar o problema manualmente (criando uma origem minimizada) para conseguir empacotar sem reintroduzir o CPF.
