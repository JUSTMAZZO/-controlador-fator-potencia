# Compila os sketches do projeto para Arduino Uno
$ErrorActionPreference = "Stop"
$env:Path = "$env:LOCALAPPDATA\arduino-cli;$env:Path"
$root = Split-Path -Parent $PSScriptRoot

Write-Host "Compilando ControladorFP..." -ForegroundColor Cyan
arduino-cli compile --fqbn arduino:avr:uno "$root\firmware\ControladorFP"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "Compilando CalibracaoSensores..." -ForegroundColor Cyan
arduino-cli compile --fqbn arduino:avr:uno "$root\firmware\CalibracaoSensores"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "OK — ambos os sketches compilaram." -ForegroundColor Green
