#Requires -Version 5.1
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# Garante que a execução parta da pasta onde o script está localizado
$ProjetoDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ProjetoDir

$UrlApp = "http://localhost:8000"

Write-Host "Subindo containers do PyDesk (PostgreSQL + Django)..." -ForegroundColor Cyan
docker compose up --build -d

Write-Host "Aguardando aplicação responder em $UrlApp..." -ForegroundColor Yellow
$Pronto = $false
for ($i = 1; $i -le 30; $i++) {
    try {
        $resposta = Invoke-WebRequest -Uri $UrlApp -UseBasicParsing -TimeoutSec 2
        if ($resposta.StatusCode -ge 200 -and $resposta.StatusCode -lt 500) {
            $Pronto = $true
            break
        }
    }
    catch {
        Start-Sleep -Seconds 1
    }
}

if ($Pronto) {
    Write-Host "Aplicação disponível! Abrindo no navegador padrão..." -ForegroundColor Green
    Start-Process $UrlApp
}
else {
    Write-Warning "O servidor não respondeu em $UrlApp dentro do tempo esperado. Verifique os logs com: docker compose logs -f web"
}