# Lição 03 — Scan de segurança que pula arquivo em silêncio atesta o que não verificou

## Sintoma

O scan de PII fecha com sucesso e o pacote é liberado:

```
RESUMO: 0 achado(s) de SEGREDO | 0 achado(s) de PII | 16 arquivo(s) varridos
LIMPO: nenhum segredo ou PII detectado pelos padroes.
```

Nada indica problema. Mas havia um `.csv` de 24 MB com mil CPFs na pasta, e ele **nunca foi lido**.

## Contexto

`skills/transferencia-projetos/scripts/checar-pii.ps1`, passo 7 do `exportar.md` — o controle que decide se um pacote de transferência pode ser compactado.

O script tinha um filtro de entrada com três condições, uma delas de tamanho:

```powershell
$arquivos = Get-ChildItem -LiteralPath $root -Recurse -File |
    Where-Object {
        $_.FullName -notmatch '[\\/]_handoff[\\/]skill[\\/]' -and
        $_.Name -notmatch $extBinarias -and
        $_.Length -le ($MaxFileSizeMB * 1MB)      # <-- descarta e nunca conta
    }
```

## Causa-raiz

O filtro **descartava** arquivos em vez de **declará-los**. Um `Where-Object` que remove itens da lista não deixa rastro: o contador `$arquivos.Count` passa a refletir só o que sobrou, e o resumo reporta "16 arquivos varridos" com a mesma naturalidade com que reportaria 17.

O limite de 20 MB não era arbitrário — existe para o scan não travar em arquivo gigante. O defeito não é o limite; é o limite **silencioso**. E o recorte pega exatamente o pior caso: extração de sistema com dado pessoal costuma passar de 20 MB, enquanto o `README.md` de 2 KB é sempre inspecionado. O controle era mais cego justamente onde o risco é maior.

O mesmo valia para binários (`.xlsx`, `.pbix`): descartados sem menção, embora sejam o formato em que dado pessoal chega em projeto de BI e Excel.

## Fix

Trocar descarte por classificação, e fazer o resultado depender disso:

```powershell
$naoInspecionados = New-Object System.Collections.Generic.List[object]
foreach ($f in (Get-ChildItem -LiteralPath $root -Recurse -File)) {
    if ($f.Name -match $extBinarias)              { $naoInspecionados.Add(...); continue }
    if ($f.Length -gt ($MaxFileSizeMB * 1MB))     { $naoInspecionados.Add(...); continue }
    $arquivos.Add($f)
}
```

E o veredicto deixou de poder afirmar mais do que sabe:

- Saída **0** só quando **tudo** foi inspecionado e nada foi achado.
- Saída **1** quando há PII **ou** arquivos não inspecionados — com a lista e o tamanho de cada um, e aviso específico para texto grande (que merece `-MaxFileSizeMB` maior) versus binário (que exige conferência manual).
- Saída **2** segue sendo bloqueio absoluto: segredo.

Verificado com um `.csv` de 23,9 MB contendo 1000 CPFs: antes seria "LIMPO / exit 0"; agora é declarado como não inspecionado, com exit 1, e ao re-rodar com `-MaxFileSizeMB 40` os 1000 achados aparecem.

## Como evitar

- [ ] Em controle de segurança, **nunca filtre com `Where-Object` sem contabilizar o que saiu**. Classifique em "inspecionado" e "não inspecionado", e exponha os dois.
- [ ] O veredicto de sucesso deve depender da **cobertura**, não só dos achados. "Nada encontrado" e "nada encontrado no que eu olhei" são afirmações diferentes.
- [ ] Todo limite de proteção (tamanho, timeout, profundidade) precisa de mensagem quando é atingido. Limite silencioso vira ponto cego permanente.
- [ ] Ao endurecer um controle, verifique se o caminho legítimo ainda conclui: aqui, projeto de BI/Excel sempre tem binário, então "re-rode até zerar" se tornaria loop infinito — a documentação passou a distinguir bloqueio (segredo) de ponto de decisão (não inspecionado).

## Sinal de alerta

Contador de itens processados que você nunca comparou com o total de itens existentes. Se o relatório diz "16 varridos" e você não sabe dizer "de quantos", o número não significa nada.

## O mesmo padrão nos outros dois scripts (achado no passe de revisão seguinte)

Depois desta lição, revisei os outros dois scripts com a mesma lente. O padrão estava nos três:

**`exportar-pacote.ps1` — cópia que falha não era detectada.** `Copy-Item` sem `-ErrorAction Stop`, e o script nunca definia `$ErrorActionPreference`. Falha de cópia em PowerShell é erro **não-terminante**: imprime no stderr, o laço continua, e o script conclui com "Projeto copiado" e saída 0 — staging silenciosamente incompleta. E o pior: neste domínio o arquivo travado é o caso **normal**, porque quem entrega um projeto às pressas está com a planilha aberta no Excel. Fix: `try/catch` por arquivo com verificação de que o destino existe, lista das falhas com a causa, e saída 1 recusando compactar pacote incompleto. Verificado travando um arquivo com `FileStream` exclusivo: detectado e nomeado.

**`exportar-pacote.ps1` — validação do zip contava sem denominador.** Reportava "37 entradas" sem nunca comparar com o total da staging: se 3 arquivos falhassem, o zip teria 34 entradas e tudo diria OK. Fix: `Cobertura: N de M arquivo(s) da staging`, com falha se divergir.

**`localizar-transcripts.ps1` — pasta vazia reportada como sucesso.** Se a pasta de transcripts existia mas estava sem nenhum `.jsonl`, imprimia `OK (slug exato) | sessoes=0` e saía **0** — o exportador seguiria como se houvesse histórico. O ramo do `-TranscriptsPath` já checava isso; o do slug, não. Fix: pasta vazia degrada para entrevista (saída 2). E a lista de candidatos por sufixo, que não escolhe caminho nenhum, passou de saída 0 para 1 (ambiguidade a resolver), marcando os candidatos sem `.jsonl` como inservíveis.

Lição da lição: **quando você acha um defeito desta família, procure os irmãos dele imediatamente.** Os três scripts foram escritos na mesma sessão, com a mesma cabeça — e por isso repetiam o mesmo descuido. Achar um e não varrer os outros deixa o furo aberto onde ninguém foi olhar.

## Referências

- `skills/transferencia-projetos/scripts/checar-pii.ps1` — bloco de classificação e o novo veredicto
- `skills/transferencia-projetos/scripts/exportar-pacote.ps1` — `try/catch` por arquivo, lista de falhas, e a linha `Cobertura: N de M`
- `skills/transferencia-projetos/scripts/localizar-transcripts.ps1` — cabeçalho com os três códigos de saída
- `skills/transferencia-projetos/referencias/checagem-pii.md` — tabela de códigos de saída e o que fazer com não inspecionados
- Lições correlatas: [01](01-regex-boundary-nao-casa-prefixo-underscore.md) e [02](02-recopia-da-origem-desfaz-anonimizacao.md) — as três são a mesma família: **um controle de segurança que reporta sucesso que não conquistou**. As duas primeiras foram achadas pela eval; esta, por revisão do próprio script depois dela.
