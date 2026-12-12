#requires -Version 5.1
[CmdletBinding()]
param([string]$BootstrapRoot)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2
if ($PSVersionTable.PSVersion -lt [version]'5.1') { throw 'Wymagany jest Windows PowerShell 5.1 lub nowszy.' }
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
        if (-not (Test-Path -LiteralPath $BootstrappedScript -PathType Leaf)) { throw 'Nie znaleziono uninstall.ps1 w pobranym archiwum.' }
        $BootstrappedContent = [IO.File]::ReadAllText($BootstrappedScript)
        $BootstrappedContent = [regex]::Replace($BootstrappedContent, '\A#requires[^\r\n]*(?:\r?\n)?', '')
        $BootstrapParameters = @{ BootstrapRoot = (Split-Path -Parent $BootstrappedScript) }
        & ([scriptblock]::Create($BootstrappedContent)) @BootstrapParameters
    }
    finally { if (Test-Path -LiteralPath $TempRoot) { Remove-Item -LiteralPath $TempRoot -Recurse -Force -ErrorAction SilentlyContinue } }
    return
}
$Dest = if ($env:CLAUDE_CONFIG_DIR) { [IO.Path]::GetFullPath($env:CLAUDE_CONFIG_DIR) } else { Join-Path $HOME '.claude' }
$Target = Join-Path $Dest 'skills'
$TargetAgents = Join-Path $Dest 'agents'
$Manifest = Join-Path $Dest '.claude-global-config-managed-skills'
$PackageManifest = Join-Path $Dest '.claude-global-config-manifest.json'
$AgentNames = @()
if (Test-Path -LiteralPath $PackageManifest -PathType Leaf) {
    try {
        $InstalledPackage = Get-Content -LiteralPath $PackageManifest -Raw | ConvertFrom-Json
        if ($InstalledPackage.package -eq 'claude-global-config' -and $InstalledPackage.managed_components.agents) { $AgentNames = @($InstalledPackage.managed_components.agents) }
    } catch { throw "Nie mozna odczytac manifestu pakietu: $PackageManifest. Niczego nie usunieto. $_" }
}
if (-not (Test-Path -LiteralPath $Manifest -PathType Leaf)) {
    Write-Host "Nie znaleziono manifestu instalacji: $Manifest"
    Write-Host 'Nie mozna bezpiecznie ustalic, ktore skille naleza do tego pakietu. Niczego nie usunieto.'
    return
}
$Managed = @(Get-Content -LiteralPath $Manifest | Where-Object { $_ -ne '' } | Sort-Object -Unique)
foreach ($Name in $Managed) { if ($Name -notmatch '^[A-Za-z0-9._-]+$' -or $Name -in @('.', '..')) { throw "Nieprawidlowa nazwa w manifescie: $Name" } }
foreach ($Name in $AgentNames) { if ($Name -notmatch '^[A-Za-z0-9._-]+$' -or $Name -in @('.', '..')) { throw "Nieprawidlowa nazwa agenta w manifescie: $Name" } }
function ConvertTo-LegacyAgentContent([string]$Path) {
    $Content = [IO.File]::ReadAllText($Path)
    $Content = [regex]::Replace($Content, '(?m)^metadata:\\r?\\n  owner: CGC\\r?\\n  package: claude-global-config\\r?\\n', '')
    $LegacySkillNames = @('backend', 'database', 'design-system', 'devops', 'end-session', 'environment-manager', 'frontend', 'project-environment-provisioning', 'start-session', 'test-runner', 'testing')
    $Lines = [regex]::Split($Content, '\\r?\\n')
    for ($Index = 0; $Index -lt $Lines.Count; $Index++) {
        foreach ($SkillName in $LegacySkillNames) {
            if ($Lines[$Index] -ceq "  - cgc-$SkillName") { $Lines[$Index] = "  - $SkillName" }
        }
    }
    return [string]::Join([string][char]10, $Lines).Replace(([string][char]13 + [char]10), [string][char]10)
}
$ManagedAgents = @()
foreach ($Name in $AgentNames) {
    $Path = Join-Path $TargetAgents ($Name + '.md')
    $SourceAgent = Join-Path (Join-Path $Root '.claude\\agents') ($Name + '.md')
    if (Test-Path -LiteralPath $Path -PathType Leaf) {
        $Owned = (Select-String -LiteralPath $Path -SimpleMatch 'owner: CGC' -Quiet) -and (Select-String -LiteralPath $Path -SimpleMatch 'package: claude-global-config' -Quiet)
        if (-not $Owned -and (Test-Path -LiteralPath $SourceAgent -PathType Leaf)) {
            $Owned = [string]::Equals((ConvertTo-LegacyAgentContent $Path), (ConvertTo-LegacyAgentContent $SourceAgent), [StringComparison]::Ordinal)
        }
        if ($Owned) { $ManagedAgents += ($Name + '.md') }
    }
}
Write-Host "Konfiguracja: $Dest"
Write-Host 'Skille zarzadzane przez ten pakiet:'
if ($Managed.Count -eq 0) { Write-Host '  (brak)' }
foreach ($Name in $Managed) { Write-Host "  - $Name $(if (Test-Path -LiteralPath (Join-Path $Target $Name)) { '(zostanie usuniety)' } else { '(nie istnieje)' })" }
Write-Host 'Agenci oznaczeni jako zarzadzani przez CGC:'
if ($ManagedAgents.Count -eq 0) { Write-Host '  (brak; pozostale definicje zostana zachowane)' }
foreach ($Name in $ManagedAgents) { Write-Host "  - $Name" }
Write-Host 'CLAUDE.md nie zostanie usuniety ani zmieniony.'
Write-Host 'Skille i agenci spoza pakietu pozostana nietkniete.'
$Confirm = Read-Host 'Usunac wymienione skille, agenty i manifesty CGC? [t/N]'
if ($Confirm -notmatch '^(t|tak|y|yes)$') { Write-Host 'Anulowano. Nie wykonano zmian.'; return }
New-Item -ItemType Directory -Force -Path $Dest | Out-Null
$Lock = Join-Path $Dest '.claude-global-config-uninstall.lock'
try { New-Item -ItemType Directory -Path $Lock -ErrorAction Stop | Out-Null } catch { throw "Inna operacja moze juz dzialac (blokada: $Lock)." }
$Stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$Backup = Join-Path $Dest "backup-claude-global-config-uninstall-$Stamp"
$RemovedSkills = @()
$RemovedAgents = @()
$ManifestMoved = $false
$PackageManifestMoved = $false
try {
    New-Item -ItemType Directory -Path $Backup | Out-Null
    foreach ($Name in $Managed) {
        $Path = Join-Path $Target $Name
        if (Test-Path -LiteralPath $Path -PathType Container) {
            Copy-Item -LiteralPath $Path -Destination (Join-Path $Backup $Name) -Recurse -Force
            $RemovedSkills += $Name
            Remove-Item -LiteralPath $Path -Recurse -Force
        }
    }
    foreach ($Name in $ManagedAgents) {
        $Path = Join-Path $TargetAgents $Name
        Copy-Item -LiteralPath $Path -Destination (Join-Path $Backup $Name) -Force
        $RemovedAgents += $Name
        Remove-Item -LiteralPath $Path -Force
    }
    Copy-Item -LiteralPath $Manifest -Destination (Join-Path $Backup 'managed-skills-manifest') -Force
    Remove-Item -LiteralPath $Manifest -Force
    $ManifestMoved = $true
    if (Test-Path -LiteralPath $PackageManifest -PathType Leaf) {
        Copy-Item -LiteralPath $PackageManifest -Destination (Join-Path $Backup 'CGC-MANIFEST.json') -Force
        Remove-Item -LiteralPath $PackageManifest -Force
        $PackageManifestMoved = $true
    }
    Write-Host "Deinstalacja zakonczona. Backup: $Backup"
}
catch {
    $Failure = $_
    $RestoreErrors = @()
    foreach ($Name in $RemovedSkills) {
        try {
            $Saved = Join-Path $Backup $Name
            if (Test-Path -LiteralPath $Saved) { New-Item -ItemType Directory -Force -Path $Target | Out-Null; Copy-Item -LiteralPath $Saved -Destination $Target -Recurse -Force }
        } catch { $RestoreErrors += ("skill {0}: {1}" -f $Name, $_) }
    }
    foreach ($Name in $RemovedAgents) {
        try {
            $Saved = Join-Path $Backup $Name
            if (Test-Path -LiteralPath $Saved) { New-Item -ItemType Directory -Force -Path $TargetAgents | Out-Null; Copy-Item -LiteralPath $Saved -Destination (Join-Path $TargetAgents $Name) -Force }
        } catch { $RestoreErrors += ("agent {0}: {1}" -f $Name, $_) }
    }
    if ($ManifestMoved -and (Test-Path -LiteralPath (Join-Path $Backup 'managed-skills-manifest'))) {
        try { Copy-Item -LiteralPath (Join-Path $Backup 'managed-skills-manifest') -Destination $Manifest -Force } catch { $RestoreErrors += ("manifest skills: {0}" -f $_) }
    }
    if ($PackageManifestMoved -and (Test-Path -LiteralPath (Join-Path $Backup 'CGC-MANIFEST.json'))) {
        try { Copy-Item -LiteralPath (Join-Path $Backup 'CGC-MANIFEST.json') -Destination $PackageManifest -Force } catch { $RestoreErrors += ("manifest package: {0}" -f $_) }
    }
    if ($RestoreErrors.Count) { throw "Deinstalacja przerwana; rollback NIEPELNY. Backup: $Backup. Blad: $Failure. Bledy odtwarzania: $($RestoreErrors -join '; ')" }
    throw "Deinstalacja przerwana; przywrocono usuniete elementy. Backup: $Backup. Szczegoly: $Failure"
}
finally { Remove-Item -LiteralPath $Lock -Force -ErrorAction SilentlyContinue }
