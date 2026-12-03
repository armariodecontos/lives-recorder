# livesdown.ps1 - repete o lives quando a gravacao termina, com espera crescente (backoff)
# Uso: livesdown <link|usuario|cb:usuario|cam4:usuario|sc:usuario> [qualidade]

param(
    [Parameter(Position = 0)][string]$Alvo,
    [Parameter(Position = 1)][string]$Qualidade = 'best'
)

if (-not $Alvo) {
    Write-Host 'Uso: livesdown <link|usuario|cb:usuario|cam4:usuario> [qualidade]'
    Write-Host '   Exemplo: livesdown https://chaturbate.com/modelo/'
    exit 1
}

$lives = Join-Path $PSScriptRoot 'lives.ps1'
if (-not (Test-Path -LiteralPath $lives)) {
    Write-Host "Nao encontrei o lives.ps1 em $PSScriptRoot"
    exit 1
}

$delay = 5
$max = 120

Write-Host "Iniciando gravacao: $Alvo"
Write-Host '   Pressione Ctrl+C para parar.'
Write-Host ''

try {
    while ($true) {
        $inicio = Get-Date
        & $lives $Alvo $Qualidade
        $codigo = $LASTEXITCODE
        $duracao = [int]((Get-Date) - $inicio).TotalSeconds

        if ($duracao -ge 60) { $delay = 5 }

        Write-Host ''
        Write-Host "lives encerrou (codigo: $codigo, durou ${duracao}s). Reiniciando em ${delay}s... (Ctrl+C para parar)"
        Start-Sleep -Seconds $delay

        if ($duracao -lt 60) { $delay = [Math]::Min($max, $delay * 2) }
    }
}
finally {
    Write-Host ''
    Write-Host 'Gravacao encerrada pelo usuario.'
}
