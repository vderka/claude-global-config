param([switch]$Yes)
$ErrorActionPreference = 'Stop'
git -C $PSScriptRoot pull --ff-only
if ($LASTEXITCODE -ne 0) { throw 'git pull nie powiódł się; instalacja nie została uruchomiona.' }
$Installer = Join-Path $PSScriptRoot 'install.ps1'
if ($Yes) { & $Installer -Sync -Yes } else { & $Installer -Sync }
