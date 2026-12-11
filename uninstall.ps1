#requires -Version 5.1
[CmdletBinding()]
param([string]$BootstrapRoot)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2

if ($PSVersionTable.PSVersion -lt [version]'5.1') { throw 'Wymagany jest Windows PowerShell 5.1 lub nowszy.' }

# Support one-line uninstallation:
# irm https://raw.githubusercontent.com/vderka/claude-global-config/main/uninstall.ps1 | iex
$Root = if ($BootstrapRoot) { [IO.Path]::GetFullPath($BootstrapRoot) } else { $PSScriptRoot }
$SourceCandidate = if ($Root) { Join-Path $Root '.claude\skills' } else { $null }
if (-not $SourceCandidate -or -not (Test-Path -LiteralPath $SourceCandidate -PathType Container)) {
    $TempRoot = Join-Path ([IO.Path]::GetTempPath()) ("claude-global-config-uninstall-" + [guid]::NewGuid().ToString('N'))
    $Archive = Join-Path $TempRoot 'source.zip'
    try {
        New-Item -ItemType Directory -Path $TempRoot -Force | Out-Null
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri 'https://github.com/vderka/claude-global-config/archive/refs/heads/main.zip' -OutFile $Archive -UseBasicParsing
        Expand-Archive -LiteralPath $Archive -DestinationPath $TempRoot -Force
        $BootstrappedScript = Join-Path $TempRoot 'claude-global-config-main\uninstall.ps1'
        if (-not (Test-Path -LiteralPath $BootstrappedScript -PathType Leaf)) {
            throw 'Nie znaleziono uninstall.ps1 w pobranym archiwum.'
        }
        # Execute the downloaded source as a script block in this process. This avoids
        # launching a second .ps1 file, which can be blocked by ExecutionPolicy.
        $BootstrappedContent = [IO.File]::ReadAllText($BootstrappedScript)
        $BootstrappedContent = [regex]::Replace($BootstrappedContent, '\A#requires[^\r\n]*(?:\r?\n)?', '')
        $BootstrapParameters = @{ BootstrapRoot = (Split-Path -Parent $BootstrappedScript) }
        & ([scriptblock]::Create($BootstrappedContent)) @BootstrapParameters
    }
    finally {
        if (Test-Path -LiteralPath $TempRoot) { Remove-Item -LiteralPath $TempRoot -Recurse -Force -ErrorAction SilentlyContinue }
    }
    return
}

$Dest = if ($env:CLAUDE_CONFIG_DIR) { [IO.Path]::GetFullPath($env:CLAUDE_CONFIG_DIR) } else { Join-Path $HOME '.claude' }
$Target = Join-Path $Dest 'skills'
$Manifest = Join-Path $Dest '.claude-global-config-managed-skills'
$PackageManifest = Join-Path $Dest '.claude-global-config-manifest.json'

if (-not (Test-Path -LiteralPath $Manifest -PathType Leaf)) {
    Write-Host "Nie znaleziono manifestu instalacji: $Manifest"
    Write-Host 'Nie mozna bezpiecznie ustalic, ktore skille naleza do tego pakietu. Niczego nie usunieto.'
    exit 0
}

$Managed = @(Get-Content -LiteralPath $Manifest | Where-Object { $_ -ne '' } | Sort-Object -Unique)
foreach ($Name in $Managed) {
    if ($Name -notmatch '^[A-Za-z0-9._-]+$' -or $Name -in @('.', '..')) {
        throw "Nieprawidlowa nazwa w manifescie: $Name"
    }
}

Write-Host "Konfiguracja: $Dest"
Write-Host 'Skille oznaczone jako zarzadzane przez ten pakiet:'
if ($Managed.Count -eq 0) { Write-Host '  (brak)' }
foreach ($Name in $Managed) {
    $Path = Join-Path $Target $Name
    Write-Host "  - $Name $(if (Test-Path -LiteralPath $Path) { '(zostanie usuniety)' } else { '(nie istnieje)' })"
}
Write-Host ''
Write-Host 'CLAUDE.md nie zostanie usuniety ani zmieniony.'
Write-Host 'Skille spoza manifestu pozostana nietkniete.'
$Confirm = Read-Host 'Usunac wymienione skille i manifest? [t/N]'
if ($Confirm -notmatch '^(t|tak|y|yes)$') {
    Write-Host 'Anulowano. Nie wykonano zmian.'
    exit 0
}

$Stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$Backup = Join-Path $Dest "backup-claude-global-config-uninstall-$Stamp"
New-Item -ItemType Directory -Path $Backup -Force | Out-Null
$Removed = @()
try {
    foreach ($Name in $Managed) {
        $Path = Join-Path $Target $Name
        if (Test-Path -LiteralPath $Path -PathType Container) {
            $BackupPath = Join-Path $Backup $Name
            Copy-Item -LiteralPath $Path -Destination $BackupPath -Recurse -Force
            Remove-Item -LiteralPath $Path -Recurse -Force
            $Removed += $Name
        }
    }
    Copy-Item -LiteralPath $Manifest -Destination (Join-Path $Backup 'managed-skills-manifest') -Force
    Remove-Item -LiteralPath $Manifest -Force
    if (Test-Path -LiteralPath $PackageManifest -PathType Leaf) { Copy-Item -LiteralPath $PackageManifest -Destination (Join-Path $Backup 'CGC-MANIFEST.json') -Force; Remove-Item -LiteralPath $PackageManifest -Force }
    Write-Host "Deinstalacja zakonczona. Backup: $Backup"
}
catch {
    Write-Error "Deinstalacja przerwana. Kopia zapasowa: $Backup. Szczegoly: $_"
    throw
}
