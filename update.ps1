#requires -Version 5.1
[CmdletBinding()]
param([switch]$Audit)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2

$Root = $PSScriptRoot
if (-not $Root) { throw 'Uruchom update.ps1 z lokalnego klona repozytorium.' }
$Branch = (& git -C $Root branch --show-current).Trim()
if ($LASTEXITCODE -ne 0) { throw 'Nie mozna ustalic galezi Git.' }
if ($Branch -ne 'main') { throw "Aktualizacja jest dozwolona tylko na galezi main. Biezaca galaz: $Branch" }

$Status = & git -C $Root status --porcelain
if ($LASTEXITCODE -ne 0) { throw 'Nie mozna sprawdzic stanu repozytorium.' }
if ($Status) { throw 'Repozytorium ma lokalne zmiany. Zapisz je lub odloz przed aktualizacja.' }

$Installer = Join-Path $Root 'install.ps1'
if (-not (Test-Path -LiteralPath $Installer -PathType Leaf)) { throw "Nie znaleziono instalatora: $Installer" }

if ($Audit) {
    Write-Host 'AUDYT lokalnego klona: repozytorium nie bedzie aktualizowane (git pull nie zostanie wykonany).'
    & $Installer -Audit
    if ($LASTEXITCODE -ne 0) { throw 'Audyt instalatora zakonczyl sie bledem.' }
    exit 0
}

& git -C $Root pull --ff-only origin main
if ($LASTEXITCODE -ne 0) { throw 'git pull nie powiodl sie; instalacja nie zostala uruchomiona.' }

& $Installer
if ($LASTEXITCODE -ne 0) { throw 'Instalator zakonczyl sie bledem.' }
