<#
.SYNOPSIS
  Scan de segredos e PII para o pacote de transferencia (projeto).
.DESCRIPTION
  Alvo esperado: a pasta de STAGING INTEIRA (projeto/ + _handoff/ + CLAUDE.md + manifest.json),
  como ULTIMO passo antes da compactacao. Tambem usado sobre .jsonl no ramo de transcripts brutos.
  Ignora _handoff/skill/ (conteudo estatico da propria skill, contem regexes de exemplo).
  Saida: um achado por linha (arquivo | linha | padrao | trecho MASCARADO). Nunca ecoa o valor completo.
  Exit codes: 0 = limpo; 1 = apenas PII (fluxo de decisao com o exportador); 2 = SEGREDO presente (bloqueia o zip).
.EXAMPLE
  .\checar-pii.ps1 -Path C:\Temp\transferencia-meuprojeto\staging
#>
param(
    [Parameter(Mandatory)][string]$Path,
    [int]$MaxFileSizeMB = 20
)

$extBinarias = '\.(exe|dll|png|jpe?g|gif|ico|zip|7z|rar|pdf|pbix|pbit|xls[xbm]?|doc[xm]?|ppt[xm]?|woff2?|ttf|eot|mp[34]|avi|bin|pyc)$'

$padroesSegredo = @(
    @{ Nome = 'chave-api-generica';   Regex = '\b(sk|pk)-[A-Za-z0-9_\-]{16,}' }
    @{ Nome = 'github-token';         Regex = '\bgh[pousr]_[A-Za-z0-9]{20,}' }
    @{ Nome = 'aws-access-key';       Regex = '\bAKIA[0-9A-Z]{16}\b' }
    @{ Nome = 'slack-token';          Regex = '\bxox[baprs]-[A-Za-z0-9\-]{10,}' }
    @{ Nome = 'jwt';                  Regex = '\beyJ[A-Za-z0-9_\-]{10,}\.[A-Za-z0-9_\-]{10,}\.' }
    @{ Nome = 'chave-privada';        Regex = '-----BEGIN [A-Z ]*PRIVATE KEY-----' }
    # SEM \b inicial: 'DB_PASSWORD=x' nao casaria, porque '_' e word char e nao gera boundary
    # antes de 'PASSWORD' — e PREFIXO_PASSWORD= e justamente a convencao mais comum de .env.
    @{ Nome = 'senha-em-atribuicao';  Regex = '(?i)(senha|password|passwd|pwd|secret|api[_\-]?key|apitoken|access[_\-]?token|client[_\-]?secret)\s*[:=]\s*[^\s''"]{3,}' }
    @{ Nome = 'connection-string';    Regex = '(?i)(Server|Data Source|Host)\s*=[^;]+;.*(Password|Pwd)\s*=[^;]+' }
    @{ Nome = 'bearer';               Regex = '(?i)Authorization:\s*Bearer\s+\S{15,}' }
)

$padroesPii = @(
    @{ Nome = 'cpf';                  Regex = '\b\d{3}\.?\d{3}\.?\d{3}-?\d{2}\b' }
    @{ Nome = 'cnpj';                 Regex = '\b\d{2}\.?\d{3}\.?\d{3}/?\d{4}-?\d{2}\b' }
    @{ Nome = 'email';                Regex = '\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b' }
    @{ Nome = 'salario';              Regex = '(?i)(sal[a\u00e1]rio|remunera|venciment|holerite).{0,60}R\$\s?[\d.,]+|R\$\s?[\d.,]+.{0,60}(sal[a\u00e1]rio|remunera|venciment|holerite)' }
)

if (-not (Test-Path -LiteralPath $Path)) { Write-Output "ERRO: caminho nao existe: $Path"; exit 2 }

# Base via Get-Item (NAO Resolve-Path): Resolve-Path preserva nome curto 8.3 e a diferenca
# de normalizacao contra Get-ChildItem corromperia o caminho relativo exibido.
$root = (Get-Item -LiteralPath $Path -Force).FullName.TrimEnd('\', '/')

# Arquivo NAO inspecionado tem de ser DECLARADO, nunca descartado em silencio: um controle que
# reporta "LIMPO" sobre trabalho que nao fez e pior que controle nenhum. Extracao real com PII
# passa facil de 20 MB — pular sem avisar era um furo aberto (mesma familia das licoes 01 e 02).
$naoInspecionados = New-Object System.Collections.Generic.List[object]
$arquivos = New-Object System.Collections.Generic.List[object]

foreach ($f in (Get-ChildItem -LiteralPath $root -Recurse -File)) {
    $rel = $f.FullName.Substring($root.Length).TrimStart('\', '/')
    if ($f.FullName -match '[\\/]_handoff[\\/]skill[\\/]') { continue }   # conteudo estatico da propria skill
    if ($f.Name -match $extBinarias) {
        $naoInspecionados.Add([pscustomobject]@{ Rel = $rel; Motivo = 'binario'; MB = [math]::Round($f.Length / 1MB, 1) })
        continue
    }
    if ($f.Length -gt ($MaxFileSizeMB * 1MB)) {
        $naoInspecionados.Add([pscustomobject]@{ Rel = $rel; Motivo = "acima de $MaxFileSizeMB MB"; MB = [math]::Round($f.Length / 1MB, 1) })
        continue
    }
    $arquivos.Add($f)
}

$totalSegredos = 0
$totalPii = 0
$emailsPorArquivo = @{}

foreach ($arq in $arquivos) {
    $rel = $arq.FullName.Substring($root.Length).TrimStart('\', '/')
    $numLinha = 0
    foreach ($linha in [System.IO.File]::ReadLines($arq.FullName)) {
        $numLinha++
        foreach ($p in $padroesSegredo) {
            foreach ($m in [regex]::Matches($linha, $p.Regex)) {
                $trecho = $m.Value.Substring(0, [Math]::Min(6, $m.Value.Length)) + '***'
                Write-Output "SEGREDO | $rel | linha $numLinha | $($p.Nome) | $trecho"
                $totalSegredos++
            }
        }
        foreach ($p in $padroesPii) {
            foreach ($m in [regex]::Matches($linha, $p.Regex)) {
                if ($p.Nome -eq 'email') {
                    if (-not $emailsPorArquivo.ContainsKey($rel)) {
                        $emailsPorArquivo[$rel] = [pscustomobject]@{ Distintos = (New-Object System.Collections.Generic.HashSet[string]); Ocorrencias = 0; Tabular = ($arq.Extension -match '^\.(csv|tsv|txt)$') }
                    }
                    [void]$emailsPorArquivo[$rel].Distintos.Add($m.Value.ToLower())
                    $emailsPorArquivo[$rel].Ocorrencias++
                } else {
                    $trecho = $m.Value.Substring(0, [Math]::Min(6, $m.Value.Length)) + '***'
                    Write-Output "PII | $rel | linha $numLinha | $($p.Nome) | $trecho"
                    $totalPii++
                }
            }
        }
    }
}

# E-mail: 1-2 enderecos de contato num README nao e base de dados. Alerta quando ha sinal de
# COLUNA de dado pessoal. Contar so distintos nao basta: um CSV com o mesmo e-mail repetido em
# 11 linhas e uma coluna de aprovador e passava batido (gap achado na eval do golden bi-dashboard).
foreach ($kv in $emailsPorArquivo.GetEnumerator()) {
    $info = $kv.Value
    $motivo = $null
    if ($info.Distintos.Count -gt 10) { $motivo = "$($info.Distintos.Count) e-mails distintos" }
    elseif ($info.Ocorrencias -ge 10) { $motivo = "$($info.Ocorrencias) ocorrencias ($($info.Distintos.Count) distinto(s)) — provavel coluna" }
    elseif ($info.Tabular -and $info.Ocorrencias -ge 3) { $motivo = "arquivo tabular com $($info.Ocorrencias) ocorrencia(s) — provavel coluna de e-mail" }
    if ($motivo) {
        Write-Output "PII | $($kv.Key) | (arquivo) | email-em-coluna | $motivo"
        $totalPii++
    }
}

Write-Output ""
if ($naoInspecionados.Count -gt 0) {
    $grandes = @($naoInspecionados | Where-Object { $_.Motivo -ne 'binario' })
    Write-Output "NAO INSPECIONADOS ($($naoInspecionados.Count) arquivo(s)) — o scan nao viu o conteudo destes:"
    foreach ($ni in $naoInspecionados) { Write-Output ("  {0}  ({1}, {2} MB)" -f $ni.Rel, $ni.Motivo, $ni.MB) }
    if ($grandes.Count -gt 0) {
        Write-Output "  >> ATENCAO: $($grandes.Count) arquivo(s) de TEXTO ficaram fora por tamanho. Extracao grande e"
        Write-Output "     justamente onde PII costuma estar. Inspecione a mao, ou re-rode com -MaxFileSizeMB maior."
    }
    Write-Output "  >> Binario nao e legivel por padrao: confira o conteudo na ferramenta nativa antes de empacotar."
    Write-Output ""
}
Write-Output "RESUMO: $totalSegredos achado(s) de SEGREDO | $totalPii achado(s) de PII | $($arquivos.Count) arquivo(s) varridos | $($naoInspecionados.Count) nao inspecionado(s)"
if ($totalSegredos -gt 0) {
    Write-Output "BLOQUEADO: remova/substitua os segredos (placeholder <credencial: obter com o dono/TI>) e re-rode o scan. O pacote NAO pode ser compactado assim."
    exit 2
}
if ($totalPii -gt 0) {
    Write-Output "ATENCAO: aplique o fluxo incluir/anonimizar/excluir com o exportador (ver referencias/checagem-pii.md) e re-rode."
    exit 1
}
if ($naoInspecionados.Count -gt 0) {
    Write-Output "LIMPO NOS ARQUIVOS VARRIDOS — mas $($naoInspecionados.Count) arquivo(s) nao foram inspecionados (lista acima)."
    Write-Output "Isto NAO e um pacote atestado como limpo: decida sobre os nao inspecionados antes de compactar."
    exit 1
}
Write-Output "LIMPO: nenhum segredo ou PII detectado pelos padroes, e todos os arquivos foram inspecionados."
Write-Output "(Lembrete: scan por padrao tem falsos negativos — as exclusoes estruturais sao a primeira barreira.)"
exit 0
