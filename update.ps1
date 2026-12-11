param([switch]$Audit)
$ErrorActionPreference = 'Stop'
git -C $PSScriptRoot pull --ff-only
if ($LASTEXITCODE -ne 0) { throw 'git pull nie powiódł się; instalacja nie została uruchomiona.' }
$Installer = Join-Path $PSScriptRoot 'install.ps1'
if ($Audit) { & $Installer -Audit }
else { & $Installer }
if ($LASTEXITCODE -ne 0) { throw 'Instalator zakończył się błędem.' }
