<#
.SYNOPSIS
  Localiza a pasta de transcripts do Claude Code (~/.claude/projects/<slug>) para um projeto.
.DESCRIPTION
  Uso pela skill transferencia-projetos (modo exportar, passo de destilacao).
  Regra do slug: caminho absoluto do projeto com todo caractere fora de [A-Za-z0-9] trocado por '-'.
  Com -TranscriptsPath, valida e usa o caminho informado (override para eval e pastas movidas).
  Exit codes: 0 = UM caminho resolvido, com pelo menos 1 sessao;
              1 = ambiguidade (varios candidatos) — o exportador escolhe e repassa em -TranscriptsPath;
              2 = nao encontrado, ou pasta existe mas sem nenhum .jsonl (seguir em degradacao: fonte = entrevista).
  Pasta vazia NUNCA e reportada como sucesso — ver licao 03.
.EXAMPLE
  .\localizar-transcripts.ps1 -ProjectPath "C:\Users\fulano\Dev\Meu Projeto"
  .\localizar-transcripts.ps1 -TranscriptsPath "C:\evals\goldens\rpa\transcripts"
#>
param(
    [string]$ProjectPath = (Get-Location).Path,
    [string]$TranscriptsPath
)

function Get-JsonlInfo([string]$dir) {
    $jsonl = @(Get-ChildItem -LiteralPath $dir -Filter *.jsonl -File -ErrorAction SilentlyContinue)
    [pscustomobject]@{
        Caminho  = (Resolve-Path -LiteralPath $dir).Path
        Sessoes  = $jsonl.Count
        TamanhoMB = [math]::Round((($jsonl | Measure-Object Length -Sum).Sum) / 1MB, 1)
    }
}

if ($TranscriptsPath) {
    if (-not (Test-Path -LiteralPath $TranscriptsPath -PathType Container)) {
        Write-Output "ERRO: -TranscriptsPath nao existe: $TranscriptsPath"
        exit 2
    }
    $info = Get-JsonlInfo $TranscriptsPath
    if ($info.Sessoes -eq 0) {
        Write-Output "ERRO: nenhum .jsonl em $TranscriptsPath"
        exit 2
    }
    Write-Output "OK (override): $($info.Caminho) | sessoes=$($info.Sessoes) | tamanho=$($info.TamanhoMB)MB"
    Write-Output "AVISO: valide a correspondencia — abra 1 transcript e confira se menciona arquivos deste projeto."
    exit 0
}

$base = Join-Path $env:USERPROFILE ".claude\projects"
if (-not (Test-Path -LiteralPath $base)) {
    Write-Output "NAO ENCONTRADO: $base nao existe nesta maquina (sem uso de Claude Code?). Seguir com fonte=entrevista."
    exit 2
}

$abs = (Resolve-Path -LiteralPath $ProjectPath).Path
$slug = $abs -replace '[^A-Za-z0-9]', '-'
$dir = Join-Path $base $slug

if (Test-Path -LiteralPath $dir) {
    $info = Get-JsonlInfo $dir
    # Pasta existir nao e a mesma coisa que haver transcript: pasta vazia sobrevive a exclusao de
    # sessao e a projeto que nunca foi aberto no Claude Code. Reportar "OK ... sessoes=0" com exit 0
    # faria o exportador seguir como se houvesse historico (licao 03: sucesso nao conquistado).
    if ($info.Sessoes -eq 0) {
        Write-Output "NAO ENCONTRADO: a pasta $($info.Caminho) existe mas esta SEM nenhum .jsonl. Seguir com fonte=entrevista."
        exit 2
    }
    Write-Output "OK (slug exato): $($info.Caminho) | sessoes=$($info.Sessoes) | tamanho=$($info.TamanhoMB)MB"
    exit 0
}

# Fallback: match por sufixo (projeto pode ter sido movido de pasta-mae)
$nomeSlug = (Split-Path $abs -Leaf) -replace '[^A-Za-z0-9]', '-'
$candidatos = @(Get-ChildItem -LiteralPath $base -Directory | Where-Object { $_.Name -like "*$nomeSlug" })

if ($candidatos.Count -eq 0) {
    Write-Output "NAO ENCONTRADO: nem slug exato ($slug) nem sufixo (*$nomeSlug). Seguir com fonte=entrevista."
    exit 2
}

# Nenhum caminho foi resolvido aqui — quem decide e o exportador. Sair 0 (sucesso) faria o chamador
# seguir como se um caminho tivesse sido escolhido. Saida 1 = ambiguidade a resolver.
Write-Output "CANDIDATOS por sufixo — NENHUM caminho foi escolhido automaticamente."
Write-Output "Confirme com o exportador qual corresponde ao projeto e passe-o em -TranscriptsPath:"
foreach ($c in $candidatos) {
    $info = Get-JsonlInfo $c.FullName
    $nota = if ($info.Sessoes -eq 0) { '  <- SEM .jsonl, nao serve' } else { '' }
    Write-Output "  $($info.Caminho) | sessoes=$($info.Sessoes) | tamanho=$($info.TamanhoMB)MB$nota"
}
exit 1
