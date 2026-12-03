# livesfix.ps1 - converte arquivos .ts pendentes para MKV
# Uso: livesfix [arquivo.ts | pasta ...]
# Sem argumentos: procura .ts na pasta base de downloads

param(
    [Parameter(ValueFromRemainingArguments = $true)][string[]]$Alvos
)

$BaseDir = if ($env:LIVES_DIR) { $env:LIVES_DIR } else { '__BASE_DIR__' }

function Test-Filled([string]$Path) {
    return ((Test-Path -LiteralPath $Path -PathType Leaf) -and ((Get-Item -LiteralPath $Path).Length -gt 0))
}

if (-not $Alvos -or $Alvos.Count -eq 0) {
    if ($BaseDir -like '__BASE_*') {
        Write-Host 'Pasta de downloads nao configurada. Rode o install.ps1, defina LIVES_DIR ou informe uma pasta.'
        exit 1
    }
    $Alvos = @($BaseDir)
}
if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    Write-Host 'Nao encontrei o ffmpeg no PATH. Instale-o (winget) e abra um novo terminal.'
    exit 1
}

$ok = 0; $fail = 0; $skip = 0

function Convert-Ts([string]$ts) {
    $mkv = [System.IO.Path]::ChangeExtension($ts, '.mkv')

    if (-not (Test-Filled $ts)) {
        Write-Host "Vazio, removendo: $ts"
        Remove-Item -LiteralPath $ts -Force -ErrorAction SilentlyContinue
        return
    }
    if (Test-Filled $mkv) {
        Write-Host "MKV ja existe, pulando: $mkv"
        $script:skip++
        return
    }

    Write-Host "Convertendo: $ts"
    $convertido = $false
    try {
        & ffmpeg -nostdin -hide_banner -loglevel error -y -i $ts -c copy $mkv
        $convertido = (($LASTEXITCODE -eq 0) -and (Test-Filled $mkv))
    }
    finally {
        if (-not $convertido) { Remove-Item -LiteralPath $mkv -Force -ErrorAction SilentlyContinue }
    }

    if ($convertido) {
        Remove-Item -LiteralPath $ts -Force
        Write-Host "Pronto: $mkv"
        $script:ok++
    } else {
        Write-Host "Falhou, mantendo o .ts: $ts"
        $script:fail++
    }
}

$arquivos = New-Object System.Collections.Generic.List[string]
foreach ($alvo in $Alvos) {
    if (Test-Path -LiteralPath $alvo -PathType Container) {
        Get-ChildItem -LiteralPath $alvo -Recurse -File |
            Where-Object { $_.Extension -ieq '.ts' } |
            ForEach-Object { $arquivos.Add($_.FullName) }
    }
    elseif (Test-Path -LiteralPath $alvo -PathType Leaf) {
        if ([System.IO.Path]::GetExtension($alvo) -ieq '.ts') {
            $arquivos.Add((Resolve-Path -LiteralPath $alvo).Path)
        } else {
            Write-Host "Ignorado (nao e .ts): $alvo"
        }
    }
    else {
        Write-Host "Nao encontrado: $alvo"
    }
}

foreach ($arquivo in $arquivos) { Convert-Ts $arquivo }

Write-Host ''
Write-Host "Convertidos: $ok | Falhas: $fail | Pulados: $skip"
if ($fail -gt 0) { exit 1 }
exit 0
