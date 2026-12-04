# Uso: .\upload.ps1 -Sketch ControladorFP -Port COM3
#      .\upload.ps1 -Sketch CalibracaoSensores -Port COM3
param(
  [ValidateSet("ControladorFP", "CalibracaoSensores")]
  [string]$Sketch = "ControladorFP",
  [Parameter(Mandatory = $true)]
  [string]$Port
)

$ErrorActionPreference = "Stop"
$env:Path = "$env:LOCALAPPDATA\arduino-cli;$env:Path"
$root = Split-Path -Parent $PSScriptRoot
$path = Join-Path $root "firmware\$Sketch"

Write-Host "Upload $Sketch -> $Port" -ForegroundColor Cyan
arduino-cli compile --upload --fqbn arduino:avr:uno -p $Port $path
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host "Upload concluido." -ForegroundColor Green
