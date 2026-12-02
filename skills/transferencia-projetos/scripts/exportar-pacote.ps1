<#
.SYNOPSIS
  Monta a staging do pacote de transferencia e gera o zip portatil (projeto).
.DESCRIPTION
  - Copia o projeto para <staging>\projeto\ aplicando EXCLUSOES ESTRUTURAIS (segredos, dependencias, dados operacionais).
  - Copia a skill para <staging>\_handoff\skill\ (auto-propagacao), se -SkillPath informado.
  - Com -ZipPath: compacta a staging INTEIRA usando System.IO.Compression com entradas normalizadas
    para '/' (NUNCA usa Compress-Archive — no PowerShell 5.1 ele grava '\' e o zip quebra no Linux/Cowork).
  - Valida o zip: nenhuma entrada com '\'; CLAUDE.md presente; _handoff/skill/SKILL.md presente (se -SkillPath).
  - -DryRun: apenas lista o que seria copiado e o que foi excluido, sem copiar nada.
  IMPORTANTE: este script NAO substitui o scan de PII (checar-pii.ps1), que roda sobre a staging
  montada como ULTIMO passo antes do zip.
.EXAMPLE
  .\exportar-pacote.ps1 -ProjectPath C:\Dev\MeuProjeto -StagingPath $env:TEMP\transf-meuprojeto -DryRun
  .\exportar-pacote.ps1 -ProjectPath C:\Dev\MeuProjeto -StagingPath $env:TEMP\transf-meuprojeto -SkillPath "$env:USERPROFILE\.claude\skills\transferencia-projetos" -ZipPath C:\Dev\meuprojeto-transferencia-2026-08-03.zip
#>
param(
    [Parameter(Mandatory)][string]$ProjectPath,
    [Parameter(Mandatory)][string]$StagingPath,
    [string]$SkillPath,
    [string]$ZipPath,
    [switch]$DryRun,
    # Compacta a staging COMO ESTA, sem recopiar o projeto. OBRIGATORIO no passo 8 do
    # exportar.md: sem isto, a recopia da origem DESFAZ as correcoes de PII do passo 7
    # e reintroduz o dado sensivel no pacote (ver licao 02).
    [switch]$SomenteZip
)

$dirsExcluidos = @('node_modules', '.venv', 'venv', '__pycache__', 'dist', 'build', '.next', '.turbo', 'coverage', '.git', '.pytest_cache', '.ruff_cache', '.mypy_cache')
$relDirsExcluidos = @('dados\entrada', 'dados\saida')
$patternsExcluidos = @('*.log', '.env', '.env.*', '*.pem', '*.pfx', '*.p12', '*.key', 'id_rsa*', 'credentials.json', 'secrets.*', 'local.settings.json', 'settings.local.json', '*.bak', '*.tmp')
$excecoes = @('.env.example')

if ($SomenteZip) {
    if (-not $ZipPath) { throw '-SomenteZip exige -ZipPath.' }
    if (-not (Test-Path -LiteralPath $StagingPath -PathType Container)) { throw "StagingPath nao existe: $StagingPath" }
    Write-Output '=== -SomenteZip: compactando a staging existente, SEM recopiar o projeto ==='
    Write-Output 'Confirme que o scan de PII (checar-pii.ps1) rodou sobre esta staging e esta limpo.'
}

if (-not $SomenteZip -and -not (Test-Path -LiteralPath $ProjectPath -PathType Container)) { throw "ProjectPath nao existe: $ProjectPath" }
# Base via Get-Item (NAO Resolve-Path): Resolve-Path preserva nome curto 8.3 enquanto
# Get-ChildItem devolve o caminho expandido — a diferenca corrompe o caminho relativo.
$src = (Get-Item -LiteralPath $ProjectPath -Force).FullName.TrimEnd('\', '/')

function Get-CaminhoRelativo([string]$full, [string]$base) {
    if (-not $full.StartsWith($base, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "Caminho fora da base — normalizacao divergente: base='$base' full='$full'"
    }
    return $full.Substring($base.Length).TrimStart('\', '/')
}

function Test-Excluido([System.IO.FileInfo]$f, [string]$rel) {
    if ($excecoes -contains $f.Name) { return $null }
    $partes = @($rel -split '[\\/]')
    foreach ($d in $dirsExcluidos) { if ($partes -contains $d) { return "dir-excluido:$d" } }
    foreach ($rd in $relDirsExcluidos) {
        # casa em qualquer profundidade: <pai>/dados/entrada/... tambem e excluido
        $seq = @($rd -split '[\\/]')
        for ($i = 0; $i -le ($partes.Count - $seq.Count); $i++) {
            $bate = $true
            for ($j = 0; $j -lt $seq.Count; $j++) {
                if ($partes[$i + $j] -ne $seq[$j]) { $bate = $false; break }
            }
            if ($bate) { return "dados-operacionais:$rd" }
        }
    }
    foreach ($p in $patternsExcluidos) { if ($f.Name -like $p) { return "padrao-sensivel:$p" } }
    return $null
}

# TODA a montagem da staging (enumeracao + copia do projeto + copia da skill) fica dentro deste
# bloco. Com -SomenteZip nada aqui roda: e o que garante que o passo 8 nao desfaca as correcoes
# de PII feitas no passo 7 sobre a staging (licao 02).
if (-not $SomenteZip) {
    $todos = Get-ChildItem -LiteralPath $src -Recurse -File -Force
    $copiar = New-Object System.Collections.Generic.List[object]
    $excluidos = New-Object System.Collections.Generic.List[string]

    foreach ($f in $todos) {
        $rel = Get-CaminhoRelativo $f.FullName $src
        $motivo = Test-Excluido $f $rel
        if ($motivo) { $excluidos.Add("$rel  <-  $motivo") } else { $copiar.Add(@{ File = $f; Rel = $rel }) }
    }

    $tamanhoMB = [math]::Round((($copiar | ForEach-Object { $_.File.Length } | Measure-Object -Sum).Sum) / 1MB, 1)
    Write-Output "=== exportar-pacote: $($copiar.Count) arquivo(s) a copiar ($tamanhoMB MB) | $($excluidos.Count) excluido(s) ==="
    if ($excluidos.Count -gt 0) {
        Write-Output "--- EXCLUIDOS (estruturais — nunca viajam):"
        $excluidos | ForEach-Object { Write-Output "  $_" }
    }

    if ($DryRun) {
        Write-Output "--- DRY-RUN: lista do que SERIA copiado para projeto/:"
        $copiar | ForEach-Object { Write-Output "  $($_.Rel)" }
        Write-Output "=== DRY-RUN concluido. Nada foi copiado. ==="
        exit 0
    }

    # Montagem da staging
    # Falha de copia em PowerShell e erro NAO-TERMINANTE: sem try/catch por arquivo, um .xlsx
    # travado no Excel (o caso NORMAL de quem entrega as pressas) seria omitido do pacote e o
    # script ainda diria "copiado" com exit 0. Pacote incompleto em silencio (ver licao 03).
    $destProjeto = Join-Path $StagingPath 'projeto'
    New-Item -ItemType Directory -Force -Path $destProjeto | Out-Null
    $falhas = New-Object System.Collections.Generic.List[string]
    $copiados = 0
    foreach ($item in $copiar) {
        $dest = Join-Path $destProjeto $item.Rel
        $destDir = Split-Path $dest -Parent
        try {
            if (-not (Test-Path -LiteralPath $destDir)) { New-Item -ItemType Directory -Force -Path $destDir -ErrorAction Stop | Out-Null }
            Copy-Item -LiteralPath $item.File.FullName -Destination $dest -Force -ErrorAction Stop
            if (-not (Test-Path -LiteralPath $dest)) { throw 'destino nao existe apos a copia' }
            $copiados++
        } catch {
            $falhas.Add("$($item.Rel)  <-  $($_.Exception.Message)")
        }
    }
    Write-Output "Projeto copiado para: $destProjeto  ($copiados de $($copiar.Count) arquivo(s))"

    if ($SkillPath) {
        if (-not (Test-Path -LiteralPath (Join-Path $SkillPath 'SKILL.md'))) { throw "SkillPath invalido (sem SKILL.md): $SkillPath" }
        $destSkill = Join-Path $StagingPath '_handoff\skill'
        New-Item -ItemType Directory -Force -Path $destSkill | Out-Null
        try {
            Copy-Item -Path (Join-Path $SkillPath '*') -Destination $destSkill -Recurse -Force -ErrorAction Stop
        } catch { $falhas.Add("_handoff/skill/  <-  $($_.Exception.Message)") }
        if (-not (Test-Path -LiteralPath (Join-Path $destSkill 'SKILL.md'))) { $falhas.Add('_handoff/skill/SKILL.md  <-  nao chegou na staging') }
        Write-Output "Skill copiada para: $destSkill"
    }

    if ($falhas.Count -gt 0) {
        Write-Output ''
        Write-Output "FALHA NA COPIA — $($falhas.Count) arquivo(s) NAO chegaram na staging:"
        $falhas | ForEach-Object { Write-Output "  $_" }
        Write-Output 'Causa comum: arquivo aberto em outro programa (Excel, Power BI) ou caminho longo.'
        Write-Output 'Feche os arquivos e rode de novo. NAO compacte um pacote incompleto.'
        exit 1
    }
}

if (-not $ZipPath) {
    Write-Output "Staging montada. Proximos passos: (1) preencher _handoff/ e CLAUDE.md; (2) rodar checar-pii.ps1 na staging INTEIRA e corrigir os achados; (3) re-rodar este script com -ZipPath E -SomenteZip (sem -SomenteZip a recopia da origem desfaz as correcoes de PII)."
    exit 0
}

# Compactacao portatil (System.IO.Compression, entradas com '/')
Add-Type -AssemblyName System.IO.Compression | Out-Null
Add-Type -AssemblyName System.IO.Compression.FileSystem | Out-Null

$staging = (Get-Item -LiteralPath $StagingPath -Force).FullName.TrimEnd('\', '/')
if (Test-Path -LiteralPath $ZipPath) { Remove-Item -LiteralPath $ZipPath -Force }

$avisosCaminho = 0
$naoCompactados = New-Object System.Collections.Generic.List[string]
$arquivosStaging = @(Get-ChildItem -LiteralPath $staging -Recurse -File -Force)
$zip = [System.IO.Compression.ZipFile]::Open($ZipPath, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($f in $arquivosStaging) {
        $rel = Get-CaminhoRelativo $f.FullName $staging
        $entry = $rel.Replace('\', '/')
        if ($entry.Length -gt 200) { Write-Output "AVISO caminho longo (>200): $entry"; $avisosCaminho++ }
        try {
            [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $f.FullName, $entry) | Out-Null
        } catch {
            $naoCompactados.Add("$entry  <-  $($_.Exception.Message)")
        }
    }
} finally { $zip.Dispose() }

# Validacao do zip
$zipLeitura = [System.IO.Compression.ZipFile]::OpenRead($ZipPath)
try {
    $entradas = $zipLeitura.Entries | ForEach-Object { $_.FullName }
    $comBarra = @($entradas | Where-Object { $_ -match '\\' })
    $temClaude = $entradas -contains 'CLAUDE.md'
    $temSkill = $entradas -contains '_handoff/skill/SKILL.md'
} finally { $zipLeitura.Dispose() }

$zipMB = [math]::Round((Get-Item -LiteralPath $ZipPath).Length / 1MB, 1)
# Cobertura: contagem de entradas SEM denominador nao prova nada (licao 03). O zip tem de conter
# exatamente os arquivos da staging — se faltar um, o receptor recebe pacote incompleto.
$coberturaOk = ($entradas.Count -eq $arquivosStaging.Count) -and ($naoCompactados.Count -eq 0)
Write-Output "=== VALIDACAO DO ZIP: $ZipPath ($zipMB MB) ==="
Write-Output ("  Cobertura                : {0} de {1} arquivo(s) da staging  {2}" -f $entradas.Count, $arquivosStaging.Count, $(if ($coberturaOk) { 'OK' } else { 'FALHA — pacote INCOMPLETO' }))
Write-Output ("  Entradas com '\'         : {0}  {1}" -f $comBarra.Count, $(if ($comBarra.Count -eq 0) { 'OK' } else { 'FALHA — zip nao portatil!' }))
Write-Output ("  CLAUDE.md na raiz        : {0}" -f $(if ($temClaude) { 'OK' } else { 'FALHA — preencha a staging antes de zipar' }))
if ($SkillPath) { Write-Output ("  _handoff/skill/SKILL.md  : {0}" -f $(if ($temSkill) { 'OK' } else { 'FALHA' })) }
Write-Output ("  Avisos de caminho longo  : {0}" -f $avisosCaminho)
if ($naoCompactados.Count -gt 0) {
    Write-Output "  NAO COMPACTADOS ($($naoCompactados.Count)):"
    $naoCompactados | ForEach-Object { Write-Output "    $_" }
}

if (-not $coberturaOk -or $comBarra.Count -gt 0 -or -not $temClaude -or ($SkillPath -and -not $temSkill)) { exit 1 }
exit 0
