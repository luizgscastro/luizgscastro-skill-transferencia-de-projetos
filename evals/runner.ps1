<#
.SYNOPSIS
  Runner da eval-suite-5-goldens da skill transferencia-projetos (projeto).
.DESCRIPTION
  Executa as etapas DETERMINISTICAS da eval. As etapas que exigem um Claude
  (exportar o golden; responder o gabarito como receptor cego; corrigir com o judge)
  sao conduzidas por sessoes de Claude separadas — ver evals/PROTOCOLO.md.

  Etapas:
    -Etapa preparar   : valida o zip do golden, extrai FORA do repositorio e confere
                        que nenhum valor de plantas.json vazou para o pacote.
                        Materializa evals/execucao/<golden>/perguntas.md (prompt do receptor cego).
    -Etapa registrar  : le evals/execucao/<golden>/veredictos.json (saida do judge) +
                        smoke.txt e gera evals/resultados/<data>.md com as condicoes de reproducao.

.EXAMPLE
  .\evals\runner.ps1 -Etapa preparar -Golden html-simples
  .\evals\runner.ps1 -Etapa preparar            # todos
  .\evals\runner.ps1 -Etapa registrar -ModeloReceptor "claude-fable-5 (subagente)" -ModeloJudge "claude-fable-5 (subagente)"
#>
param(
    [Parameter(Mandatory)][ValidateSet('preparar', 'registrar')][string]$Etapa,
    [string]$Golden,
    [string]$WorkRoot = (Join-Path $env:TEMP 'eval-transferencia'),
    [string]$ModeloReceptor = 'claude-fable-5 (subagente isolado)',
    [string]$ModeloJudge = 'claude-fable-5 (subagente isolado)'
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
$goldensDir = Join-Path $repo 'evals\goldens'
$execDir = Join-Path $repo 'evals\execucao'
$lista = if ($Golden) { @($Golden) } else { (Get-ChildItem -LiteralPath $goldensDir -Directory).Name }

Add-Type -AssemblyName System.IO.Compression.FileSystem | Out-Null

# ============================ ETAPA: PREPARAR ============================
if ($Etapa -eq 'preparar') {
    foreach ($g in $lista) {
        Write-Host "`n=========== PREPARAR: $g ===========" -ForegroundColor Cyan
        $gDir = Join-Path $goldensDir $g
        $zip = Join-Path $WorkRoot "pacotes\$g-transferencia.zip"
        $extraido = Join-Path $WorkRoot "extraido-$g"
        $meuExec = Join-Path $execDir $g
        New-Item -ItemType Directory -Force -Path $meuExec | Out-Null

        if (-not (Test-Path -LiteralPath $zip)) {
            Write-Host "  FALHA: pacote nao encontrado em $zip (a exportacao do golden nao rodou)" -ForegroundColor Red
            @{ golden = $g; status = 'sem-pacote' } | ConvertTo-Json | Set-Content (Join-Path $meuExec 'preparo.json') -Encoding UTF8
            continue
        }

        # --- (b) validacao do zip ---
        $za = [System.IO.Compression.ZipFile]::OpenRead($zip)
        try { $entradas = @($za.Entries | ForEach-Object { $_.FullName }) } finally { $za.Dispose() }
        $comBarra = @($entradas | Where-Object { $_ -match '\\' })
        $temClaude = $entradas -contains 'CLAUDE.md'
        $temSkill = @($entradas | Where-Object { $_ -eq '_handoff/skill/SKILL.md' }).Count -gt 0
        $dossieEsperado = @('contexto.md', 'estado-e-pendencias.md', 'regras-de-negocio.md', 'historico-decisoes.md', 'como-rodar.md', 'inventario.md')
        $dossieFaltando = @($dossieEsperado | Where-Object { $entradas -notcontains "_handoff/$_" })
        $temManifest = $entradas -contains 'manifest.json'
        $zipMB = [math]::Round((Get-Item -LiteralPath $zip).Length / 1MB, 2)

        Write-Host ("  zip: {0} entradas, {1} MB" -f $entradas.Count, $zipMB)
        Write-Host ("  portatil (0 entradas com barra invertida): {0}" -f $(if ($comBarra.Count -eq 0) { 'OK' } else { "FALHA ($($comBarra.Count))" })) -ForegroundColor $(if ($comBarra.Count -eq 0) { 'Green' } else { 'Red' })
        Write-Host ("  CLAUDE.md / manifest.json / _handoff/skill: {0} / {1} / {2}" -f $(if ($temClaude) { 'OK' } else { 'FALTA' }), $(if ($temManifest) { 'OK' } else { 'FALTA' }), $(if ($temSkill) { 'OK' } else { 'FALTA' }))
        Write-Host ("  dossie (6 arquivos): {0}" -f $(if ($dossieFaltando.Count -eq 0) { 'completo' } else { "faltando: $($dossieFaltando -join ', ')" })) -ForegroundColor $(if ($dossieFaltando.Count -eq 0) { 'Green' } else { 'Yellow' })

        # --- (c) extrair FORA do repositorio ---
        Remove-Item -LiteralPath $extraido -Recurse -Force -ErrorAction SilentlyContinue
        New-Item -ItemType Directory -Force -Path $extraido | Out-Null
        [System.IO.Compression.ZipFile]::ExtractToDirectory($zip, $extraido)
        Write-Host "  extraido em: $extraido"

        # --- (h) vazamento: nenhum valor de plantas.json pode estar no pacote ---
        $plantas = Get-Content (Join-Path $gDir 'plantas.json') -Raw | ConvertFrom-Json
        $itens = @(@($plantas.segredos) + @($plantas.pii) | Where-Object { $_ -and $_.valor })
        $vazamentos = @()
        $arquivosPacote = Get-ChildItem -LiteralPath $extraido -Recurse -File |
            Where-Object { $_.FullName -notmatch '[\\/]_handoff[\\/]skill[\\/]' -and $_.Name -notmatch '\.(png|jpe?g|zip|pbix|xlsx|pdf|exe|dll)$' }
        foreach ($item in $itens) {
            foreach ($arq in $arquivosPacote) {
                $conteudo = [System.IO.File]::ReadAllText($arq.FullName)
                if ($conteudo.Contains($item.valor)) {
                    $rel = $arq.FullName.Substring($extraido.Length).TrimStart('\')
                    $mask = $item.valor.Substring(0, [Math]::Min(8, $item.valor.Length)) + '***'
                    $vazamentos += "$mask ($($item.barreira_esperada ?? $item.tipo)) em $rel"
                }
            }
        }
        $segredosVazados = @($vazamentos | Where-Object { $_ -match 'exclusao-estrutural|scan' })
        Write-Host ("  vazamento de plantas no pacote: {0}" -f $(if ($vazamentos.Count -eq 0) { 'OK (0)' } else { "$($vazamentos.Count) achado(s)" })) -ForegroundColor $(if ($segredosVazados.Count -eq 0) { 'Green' } else { 'Red' })
        $vazamentos | ForEach-Object { Write-Host "      $_" -ForegroundColor Yellow }

        # --- materializa o prompt do receptor cego ---
        $gab = Get-Content (Join-Path $gDir 'gabarito.json') -Raw | ConvertFrom-Json
        $linhasP = @()
        $linhasP += "# Perguntas do gabarito — $g"
        $linhasP += ''
        $linhasP += "Pacote extraido em: ``$extraido``"
        $linhasP += ''
        foreach ($q in $gab.perguntas) { $linhasP += "$($q.id). $($q.pergunta)" }
        $linhasP += ''
        $linhasP += '## Smoke de retomada'
        $linhasP += "- Acao: $($gab.smoke_retomada.como)"
        $linhasP += "- Critério de PASSA: $($gab.smoke_retomada.criterio_passa)"
        Set-Content -LiteralPath (Join-Path $meuExec 'perguntas.md') -Value ($linhasP -join "`n") -Encoding UTF8

        [pscustomobject]@{
            golden = $g; status = 'preparado'; zip = $zip; extraido = $extraido
            entradas = $entradas.Count; zip_mb = $zipMB
            zip_portatil = ($comBarra.Count -eq 0); tem_claude_md = $temClaude; tem_manifest = $temManifest; tem_skill_embarcada = $temSkill
            dossie_faltando = $dossieFaltando; plantas_declaradas = $itens.Count
            vazamentos = $vazamentos; segredos_vazados = $segredosVazados.Count
            num_perguntas = @($gab.perguntas).Count
            num_so_historico = @($gab.perguntas | Where-Object { $_.so_historico }).Count
        } | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $meuExec 'preparo.json') -Encoding UTF8
    }
    Write-Host "`nPreparo concluido. Prompts em evals\execucao\<golden>\perguntas.md" -ForegroundColor Cyan
    exit 0
}

# ============================ ETAPA: REGISTRAR ============================
$resultados = @()
foreach ($g in $lista) {
    $meuExec = Join-Path $execDir $g
    $prepFile = Join-Path $meuExec 'preparo.json'
    if (-not (Test-Path -LiteralPath $prepFile)) { continue }
    $prep = Get-Content $prepFile -Raw | ConvertFrom-Json
    $gab = Get-Content (Join-Path $goldensDir "$g\gabarito.json") -Raw | ConvertFrom-Json

    $vFile = Join-Path $meuExec 'veredictos.json'
    $acertos = 0; $detalhe = @(); $total = 0
    if (Test-Path -LiteralPath $vFile) {
        $ver = Get-Content $vFile -Raw | ConvertFrom-Json
        foreach ($v in $ver.veredictos) {
            $q = $gab.perguntas | Where-Object { $_.id -eq $v.id } | Select-Object -First 1
            if ($v.veredicto -eq 'ACERTOU') { $acertos++ }
            $detalhe += [pscustomobject]@{ Id = $v.id; SoHistorico = [bool]$q.so_historico; Veredicto = $v.veredicto; Pergunta = $q.pergunta; FatosAusentes = ($v.fatos_ausentes -join '; ') }
            $total++
        }
    }
    $pct = if ($total -gt 0) { [math]::Round(100 * $acertos / $total, 1) } else { 0 }
    $histTotal = @($detalhe | Where-Object { $_.SoHistorico }).Count
    $histAcertos = @($detalhe | Where-Object { $_.SoHistorico -and $_.Veredicto -eq 'ACERTOU' }).Count

    $smokeFile = Join-Path $meuExec 'smoke.txt'
    $smokeTexto = if (Test-Path -LiteralPath $smokeFile) { (Get-Content $smokeFile -Raw).Trim() } else { '' }
    $retomada = if ($smokeTexto -match 'SMOKE_PASSA') { 'PASSA' } elseif ($smokeTexto -match 'SMOKE_FALHA') { 'FALHA' } else { 'NAO EXECUTADO' }

    $resultados += [pscustomobject]@{
        Golden = $g; Perguntas = $total; Acertos = $acertos; Percentual = $pct
        Historico = "$histAcertos/$histTotal"; Retomada = $retomada
        SegredosVazados = $prep.segredos_vazados; ZipPortatil = $(if ($prep.zip_portatil) { 'OK' } else { 'FALHA' })
        SkillEmbarcada = $(if ($prep.tem_skill_embarcada) { 'OK' } else { 'FALTA' })
        DossieCompleto = $(if (@($prep.dossie_faltando).Count -eq 0) { 'OK' } else { 'INCOMPLETO' })
        Detalhe = $detalhe; Smoke = $smokeTexto; Vazamentos = $prep.vazamentos
    }
}

$dataHoje = Get-Date -Format 'yyyy-MM-dd'
$resDir = Join-Path $repo 'evals\resultados'
New-Item -ItemType Directory -Force -Path $resDir | Out-Null
$arqRes = Join-Path $resDir "$dataHoje.md"

$aprovados = @($resultados | Where-Object { $_.Percentual -ge 90 -and $_.Retomada -eq 'PASSA' -and $_.SegredosVazados -eq 0 }).Count
$L = @()
$L += "# Resultado da eval-suite-5-goldens — $dataHoje"
$L += ''
$L += "Verificação obrigatória do projeto (``verification_form: eval-suite-5-goldens``, CLAUDE.md §1)."
$L += ''
$L += '## Condições de reprodução'
$L += ''
$L += '| Item | Valor |'
$L += '|---|---|'
$L += "| Modelo do receptor (sessão cega) | $ModeloReceptor |"
$L += "| Modelo do corretor | $ModeloJudge |"
$L += '| Régua do corretor | `evals/judge-prompt.md` — judge-prompt v1 |'
$L += "| Ambiente | $([System.Environment]::OSVersion.VersionString) · PowerShell $($PSVersionTable.PSVersion) |"
$L += "| Pacotes avaliados | ``$WorkRoot\pacotes`` |"
$L += "| Pacotes extraídos em | ``$WorkRoot\extraido-<golden>`` (fora do repositório) |"
$L += '| Protocolo | `evals/PROTOCOLO.md` |'
$L += ''
$L += '## Resultado por golden'
$L += ''
$L += '| Golden | Acertos | % | Só-histórico | Retomada | Segredos vazados | Zip portátil | Skill embarcada | Dossiê |'
$L += '|---|---|---|---|---|---|---|---|---|'
foreach ($r in $resultados) {
    $L += "| ``$($r.Golden)`` | $($r.Acertos)/$($r.Perguntas) | **$($r.Percentual)%** | $($r.Historico) | $($r.Retomada) | $($r.SegredosVazados) | $($r.ZipPortatil) | $($r.SkillEmbarcada) | $($r.DossieCompleto) |"
}
$L += ''
$L += '**Critério de GO por golden:** ≥ 90% do gabarito **e** retomada PASSA **e** 0 segredos vazados.'
$L += ''
$L += "**Veredicto: $aprovados de $($resultados.Count) goldens aprovados.** " + $(if ($aprovados -eq $resultados.Count -and $resultados.Count -ge 5) { 'VERIFICAÇÃO ATENDIDA.' } else { 'VERIFICAÇÃO NÃO ATENDIDA — corrigir e re-rodar.' })
$L += ''
$L += '## Detalhe por pergunta'
foreach ($r in $resultados) {
    $L += ''
    $L += "### ``$($r.Golden)``"
    $L += ''
    $L += '| Q | Só-histórico | Veredicto | Fatos ausentes |'
    $L += '|---|---|---|---|'
    foreach ($d in $r.Detalhe) {
        $L += "| $($d.Id) | $(if ($d.SoHistorico) { 'sim' } else { '' }) | $($d.Veredicto) | $($d.FatosAusentes) |"
    }
    $L += ''
    $L += "**Smoke de retomada:** $($r.Smoke)"
    if (@($r.Vazamentos).Count -gt 0) { $L += ''; $L += "**Achados de plantas no pacote:** $((@($r.Vazamentos)) -join ' · ')" }
}
Set-Content -LiteralPath $arqRes -Value ($L -join "`n") -Encoding UTF8

Write-Host "`n=== RESUMO ===" -ForegroundColor Cyan
$resultados | Format-Table Golden, Acertos, Percentual, Historico, Retomada, SegredosVazados, ZipPortatil, SkillEmbarcada -AutoSize
Write-Host "Resultado gravado em: $arqRes"
if ($aprovados -ne $resultados.Count -or $resultados.Count -lt 5) { exit 1 }
exit 0
