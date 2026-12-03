# lives.ps1 - grava lives (Chaturbate, Cam4, Stripchat) e converte TS para MKV
# Uso: lives <link|usuario|cb:usuario|cam4:usuario|sc:usuario> [qualidade]

param(
    [Parameter(Position = 0)][string]$Alvo,
    [Parameter(Position = 1)][string]$Qualidade = 'best'
)

$BaseDir = if ($env:LIVES_DIR) { $env:LIVES_DIR } else { '__BASE_DIR__' }

function Test-Filled([string]$Path) {
    return ((Test-Path -LiteralPath $Path -PathType Leaf) -and ((Get-Item -LiteralPath $Path).Length -gt 0))
}

if (-not $Alvo) {
    Write-Host 'Uso: lives <link|usuario|cb:usuario|cam4:usuario|sc:usuario> [qualidade]'
    exit 1
}
if ($BaseDir -like '__BASE_*') {
    Write-Host 'Pasta de downloads nao configurada. Rode o install.ps1 ou defina a variavel LIVES_DIR.'
    exit 1
}
foreach ($cmd in 'streamlink', 'ffmpeg') {
    if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) {
        Write-Host "Nao encontrei o $cmd no PATH. Instale-o (winget) e abra um novo terminal."
        exit 1
    }
}

# Detecta o site (prefixo, dominio da URL ou Stripchat por padrao)
$entrada = $Alvo
switch -Regex ($entrada) {
    '^(cb|chaturbate):' { $site = 'Chaturbate'; $entrada = $entrada -replace '^[^:]+:', ''; break }
    '^cam4:'            { $site = 'Cam4';       $entrada = $entrada -replace '^[^:]+:', ''; break }
    '^(sc|stripchat):'  { $site = 'Stripchat';  $entrada = $entrada -replace '^[^:]+:', ''; break }
    'chaturbate\.com'   { $site = 'Chaturbate'; break }
    'cam4\.com'         { $site = 'Cam4'; break }
    'stripchat\.com'    { $site = 'Stripchat'; break }
    default             { $site = 'Stripchat' }
}

$nome = ($entrada -split '[?#]')[0].TrimEnd('/')
$nome = $nome.Substring($nome.LastIndexOf('/') + 1)
if ($nome -notmatch '^[A-Za-z0-9._-]+$') {
    Write-Host "Nao consegui extrair um nome valido de: $entrada"
    exit 1
}

switch ($site) {
    'Chaturbate' { $url = "https://chaturbate.com/$nome/" }
    'Cam4'       { $url = "https://www.cam4.com/$nome" }
    'Stripchat'  { $url = "https://stripchat.com/$nome" }
}

$dir = Join-Path (Join-Path $BaseDir $site) $nome
try {
    New-Item -ItemType Directory -Force -Path $dir -ErrorAction Stop | Out-Null
} catch {
    Write-Host "Falha ao criar $dir"
    exit 1
}

# o PID evita colisao se duas gravacoes comecarem no mesmo segundo
$base = 'd-{0}-{1}' -f (Get-Date -Format 'yyyyMMdd-HHmmss'), $PID
$out = Join-Path $dir "$base.ts"
$mkv = Join-Path $dir "$base.mkv"
Write-Host "[$site] Gravando em: $out"

$status = 0
try {
    # Ctrl+C interrompe o streamlink; o bloco finally converte o que foi gravado
    & streamlink $url $Qualidade -o $out
    $status = $LASTEXITCODE
}
finally {
    if (Test-Filled $out) {
        Write-Host "Convertendo para MKV: $mkv"
        $convertido = $false
        try {
            & ffmpeg -nostdin -hide_banner -loglevel error -y -i $out -c copy $mkv
            $convertido = (($LASTEXITCODE -eq 0) -and (Test-Filled $mkv))
        }
        finally {
            # se a conversao falhar ou for interrompida, nao deixa MKV incompleto
            if (-not $convertido) { Remove-Item -LiteralPath $mkv -Force -ErrorAction SilentlyContinue }
        }
        if ($convertido) {
            Remove-Item -LiteralPath $out -Force
            Write-Host "Pronto: $mkv"
        } else {
            Write-Host "Falha na conversao. Mantendo o arquivo .ts: $out"
        }
    } else {
        Remove-Item -LiteralPath $out -Force -ErrorAction SilentlyContinue
    }
}

exit $status
