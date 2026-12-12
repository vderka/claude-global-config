#requires -Version 5.1
[CmdletBinding()]
param(
    [switch]$Audit,
    [string]$BootstrapRoot
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2

if ($PSVersionTable.PSVersion -lt [version]'5.1') { throw 'Wymagany jest Windows PowerShell 5.1 lub nowszy.' }

# Support one-line installation:
# irm https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1 | iex
$Root = if ($BootstrapRoot) { [IO.Path]::GetFullPath($BootstrapRoot) } else { $PSScriptRoot }
$SourceCandidate = if ($Root) { Join-Path $Root '.claude\skills' } else { $null }
if (-not $SourceCandidate -or -not (Test-Path -LiteralPath $SourceCandidate -PathType Container)) {
    $TempRoot = Join-Path ([IO.Path]::GetTempPath()) ("claude-global-config-" + [guid]::NewGuid().ToString('N'))
    $Archive = Join-Path $TempRoot 'source.zip'
    try {
        New-Item -ItemType Directory -Path $TempRoot -Force | Out-Null
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri 'https://github.com/vderka/claude-global-config/archive/refs/heads/main.zip' -OutFile $Archive -UseBasicParsing
        Expand-Archive -LiteralPath $Archive -DestinationPath $TempRoot -Force
        $BootstrappedScript = Join-Path $TempRoot 'claude-global-config-main\install.ps1'
        if (-not (Test-Path -LiteralPath $BootstrappedScript -PathType Leaf)) {
            throw 'Nie znaleziono install.ps1 w pobranym archiwum.'
        }
        # Execute the downloaded source as a script block in this process. This avoids
        # launching a second .ps1 file, which can be blocked by ExecutionPolicy.
        $BootstrappedContent = [IO.File]::ReadAllText($BootstrappedScript)
        $BootstrappedContent = [regex]::Replace($BootstrappedContent, '\A#requires[^\r\n]*(?:\r?\n)?', '')
        $BootstrapParameters = @{ BootstrapRoot = (Split-Path -Parent $BootstrappedScript) }
        if ($Audit) { $BootstrapParameters.Audit = $true }
        & ([scriptblock]::Create($BootstrappedContent)) @BootstrapParameters
    }
    finally {
        if (Test-Path -LiteralPath $TempRoot) { Remove-Item -LiteralPath $TempRoot -Recurse -Force -ErrorAction SilentlyContinue }
    }
    return
}

$Dest = if ($env:CLAUDE_CONFIG_DIR) { [IO.Path]::GetFullPath($env:CLAUDE_CONFIG_DIR) } else { Join-Path $HOME '.claude' }
$Source = Join-Path $Root '.claude\skills'
$Target = Join-Path $Dest 'skills'
$SourceAgents = Join-Path $Root '.claude\agents'
$TargetAgents = Join-Path $Dest 'agents'
$Manifest = Join-Path $Dest '.claude-global-config-managed-skills'
$PackageManifest = Join-Path $Dest '.claude-global-config-manifest.json'
$SourcePackageManifest = Join-Path $Root 'CGC-MANIFEST.json'
$ClaudeSource = Join-Path $Root 'CLAUDE.md'
$ClaudeTarget = Join-Path $Dest 'CLAUDE.md'

if (-not (Test-Path -LiteralPath $Source -PathType Container)) { throw "Brak katalogu zrodlowego: $Source" }
if (-not (Test-Path -LiteralPath $SourceAgents -PathType Container)) { throw "Brak katalogu agentow: $SourceAgents" }
if (-not (Test-Path -LiteralPath $ClaudeSource -PathType Leaf)) { throw 'Brak pliku CLAUDE.md.' }
if (-not (Test-Path -LiteralPath $SourcePackageManifest -PathType Leaf)) { throw 'Brak pliku CGC-MANIFEST.json.' }
$Expected = @(Get-ChildItem -LiteralPath $Source -Directory | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') } | ForEach-Object Name | Sort-Object -Unique)
$ExpectedAgents = @(Get-ChildItem -LiteralPath $SourceAgents -File -Filter '*.md' | ForEach-Object Name | Sort-Object -Unique)
if ($ExpectedAgents.Count -eq 0) { throw 'Nie znaleziono definicji agentow.' }
foreach ($AgentFile in $ExpectedAgents) {
    $TargetAgent = Join-Path $TargetAgents $AgentFile
    if (Test-Path -LiteralPath $TargetAgent -PathType Leaf) {
        $IsCgcAgent = (Select-String -LiteralPath $TargetAgent -SimpleMatch 'owner: CGC' -Quiet) -and
            (Select-String -LiteralPath $TargetAgent -SimpleMatch 'package: claude-global-config' -Quiet)
        if (-not $IsCgcAgent) {
            $LegacySource = [IO.File]::ReadAllText((Join-Path $SourceAgents $AgentFile))
            $LegacySource = [regex]::Replace($LegacySource, '(?m)^metadata:\r?\n  owner: CGC\r?\n  package: claude-global-config\r?\n', '')
            # Normalize only known pre-cgc skill-list entries. This accepts the
            # package's exact legacy agent while preserving detection of local edits.
            $LegacySkillNames = @('backend', 'database', 'design-system', 'devops', 'end-session', 'environment-manager', 'frontend', 'project-environment-provisioning', 'start-session', 'test-runner', 'testing')
            foreach ($LegacySkillName in $LegacySkillNames) {
                $LegacySource = [regex]::Replace(
                    $LegacySource,
                    '(?m)^  - ' + [regex]::Escape($LegacySkillName) + '\r?$',
                    '  - cgc-' + $LegacySkillName
                )
            }
            $ExistingContent = [IO.File]::ReadAllText($TargetAgent)
            $CrLf = [string][char]13 + [char]10
            $NewLine = [string][char]10
            $LegacySource = $LegacySource.Replace($CrLf, $NewLine)
            $ExistingContent = $ExistingContent.Replace($CrLf, $NewLine)
            if ($ExistingContent -cne $LegacySource) {
                throw "Conflict: unmanaged or locally modified agent '$AgentFile' already exists; it will not be overwritten."
            }
        }
    }
}
if ($Expected.Count -eq 0) { throw 'Nie znaleziono skillow do instalacji.' }

$Previous = @()
if (Test-Path -LiteralPath $Manifest) {
    if (-not (Test-Path -LiteralPath $Manifest -PathType Leaf)) { throw 'Manifest nie jest zwyklym plikiem.' }
    $Previous = @(Get-Content -LiteralPath $Manifest | Where-Object { $_ -ne '' })
}
$Seen = @{}
foreach ($Name in $Previous) {
    if ($Name -notmatch '^[A-Za-z0-9._-]+$' -or $Name -in @('.', '..')) { throw "Nieprawidlowa nazwa w manifescie: $Name" }
    if ($Seen.ContainsKey($Name)) { throw "Powtorzona nazwa w manifescie: $Name" }
    $Seen[$Name] = $true
}
foreach ($Name in $Expected) {
    $ExistingSkill = Join-Path $Target $Name
    if ((Test-Path -LiteralPath $ExistingSkill -PathType Container) -and $Name -notin $Previous) {
        $SkillFile = Join-Path $ExistingSkill 'SKILL.md'
        $IsCgcSkill = (Test-Path -LiteralPath $SkillFile -PathType Leaf) -and
            (Select-String -LiteralPath $SkillFile -SimpleMatch 'owner: CGC' -Quiet) -and
            (Select-String -LiteralPath $SkillFile -SimpleMatch 'package: claude-global-config' -Quiet)
        if (-not $IsCgcSkill) { throw "Conflict: unmanaged skill '$Name' already exists; it will not be overwritten." }
    }
}
$Stale = @($Previous | Where-Object { $_ -notin $Expected } | Sort-Object -Unique)
$Local = @()
if (Test-Path -LiteralPath $Target -PathType Container) { $Local = @(Get-ChildItem -LiteralPath $Target -Directory | ForEach-Object Name | Sort-Object) }
$Extra = @($Local | Where-Object { $_ -notin $Expected -and $_ -notin $Previous })

function Test-DirectoryEqual([string]$Left, [string]$Right) {
    if (-not (Test-Path -LiteralPath $Right -PathType Container)) { return $false }
    $A = @(Get-ChildItem -LiteralPath $Left -File -Force -Recurse | ForEach-Object { $_.FullName.Substring($Left.Length).TrimStart('\') } | Sort-Object)
    $B = @(Get-ChildItem -LiteralPath $Right -File -Force -Recurse | ForEach-Object { $_.FullName.Substring($Right.Length).TrimStart('\') } | Sort-Object)
    if (Compare-Object $A $B) { return $false }
    foreach ($Relative in $A) {
        if ((Get-FileHash -LiteralPath (Join-Path $Left $Relative) -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath (Join-Path $Right $Relative) -Algorithm SHA256).Hash) { return $false }
    }
    return $true
}

$ToInstall = @()
foreach ($Name in $Expected) {
    if (-not (Test-DirectoryEqual (Join-Path $Source $Name) (Join-Path $Target $Name))) { $ToInstall += $Name }
}
$AgentsToInstall = @()
foreach ($AgentFile in $ExpectedAgents) {
    $SourceAgent = Join-Path $SourceAgents $AgentFile
    $TargetAgent = Join-Path $TargetAgents $AgentFile
    if (-not (Test-Path -LiteralPath $TargetAgent -PathType Leaf) -or (Get-FileHash -LiteralPath $SourceAgent -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $TargetAgent -Algorithm SHA256).Hash) { $AgentsToInstall += $AgentFile }
}
$ClaudeChanged = -not (Test-Path -LiteralPath $ClaudeTarget -PathType Leaf)
if (-not $ClaudeChanged) { $ClaudeChanged = (Get-FileHash -LiteralPath $ClaudeSource -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $ClaudeTarget -Algorithm SHA256).Hash }
$ManifestChanged = -not (Test-Path -LiteralPath $Manifest -PathType Leaf)
$PackageManifestChanged = -not (Test-Path -LiteralPath $PackageManifest -PathType Leaf)
if (-not $PackageManifestChanged) { $PackageManifestChanged = (Get-FileHash -LiteralPath $SourcePackageManifest -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $PackageManifest -Algorithm SHA256).Hash }
$WouldChange = ($ToInstall.Count -gt 0 -or $AgentsToInstall.Count -gt 0 -or $ClaudeChanged -or $ManifestChanged -or $PackageManifestChanged)

Write-Host "Zrodlo: $Source"
Write-Host "Cel: $Dest"
Write-Host "Nowe lub aktualizowane skille: $(if ($ToInstall.Count) { $ToInstall -join ', ' } else { '(brak)' })"
Write-Host "Nieaktualne skille zarzadzane: $(if ($Stale.Count) { $Stale -join ', ' } else { '(brak)' })"
Write-Host "Lokalne skille spoza manifestu (zostana zachowane): $(if ($Extra.Count) { $Extra -join ', ' } else { '(brak)' })"
Write-Host "Agenci (dodanie/aktualizacja): $(if ($AgentsToInstall.Count) { $AgentsToInstall -join ', ' } else { '(brak)' })"
Write-Host "CLAUDE.md: $(if ($ClaudeChanged) { 'wymaga aktualizacji' } else { 'bez zmian' })"
if (-not (Test-Path -LiteralPath $Manifest)) { Write-Host 'Brak manifestu: istniejace skille nie beda uznawane za zarzadzane.' }
if ($Audit) { Write-Host 'AUDYT: tryb tylko do odczytu; nie wykonano zmian.'; return }

$Remove = @()
foreach ($Name in $Stale) {
    $Answer = Read-Host "Usunac nieaktualny skill '$Name'? [t/N]"
    if ($Answer -match '^(t|tak|y|yes)$') { $Remove += $Name }
}
Write-Host ''
Write-Host 'Plan:'
Write-Host "  Aktualizacja skills: $(if ($ToInstall.Count) { $ToInstall -join ', ' } else { '(brak)' })"
Write-Host "  Aktualizacja agentow: $(if ($AgentsToInstall.Count) { $AgentsToInstall -join ', ' } else { '(brak)' })"
Write-Host "  Usuwanie: $(if ($Remove.Count) { $Remove -join ', ' } else { '(brak)' })"
Write-Host "  CLAUDE.md: $(if ($ClaudeChanged) { 'aktualizacja' } else { 'bez zmian' })"
if (-not $WouldChange -and $Remove.Count -eq 0) { Write-Host 'Konfiguracja jest aktualna.'; return }
$Confirm = Read-Host 'Wykonac powyzszy plan? [t/N]'
if ($Confirm -notmatch '^(t|tak|y|yes)$') { Write-Host 'Anulowano. Nie wykonano zmian.'; return }

New-Item -ItemType Directory -Force -Path $Dest | Out-Null
$Lock = Join-Path $Dest '.claude-global-config-install.lock'
try { New-Item -ItemType Directory -Path $Lock -ErrorAction Stop | Out-Null } catch { throw "Inna instalacja moze juz dzialac (blokada: $Lock)." }
$Stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$Backup = Join-Path $Dest "backup-claude-global-config-$Stamp"
$Stage = Join-Path $Dest ".claude-global-config-stage-$Stamp"
$AgentsStage = Join-Path $Dest ".claude-global-config-agents-stage-$Stamp"
$AgentsOriginal = Join-Path $Backup 'agents-original'
$AgentsOldMoved = $false
$AgentsNewMoved = $false
$OldMoved = $false
$NewMoved = $false
$ManifestStage = Join-Path $Dest ".managed-skills-$Stamp.tmp"
$ClaudeStage = Join-Path $Dest ".CLAUDE-$Stamp.tmp"

function Copy-DirectoryRobust([string]$From, [string]$To) {
    if (-not (Test-Path -LiteralPath $From -PathType Container)) {
        throw "Brak katalogu zrodlowego kopii: $From"
    }
    New-Item -ItemType Directory -Path $To -Force | Out-Null
    $Robocopy = Get-Command 'robocopy.exe' -ErrorAction Stop
    & $Robocopy.Source $From $To /E /COPY:DAT /DCOPY:DAT /R:2 /W:1 /NFL /NDL /NJH /NJS /NP
    $Code = $LASTEXITCODE
    if ($Code -ge 8) {
        throw "Robocopy nie skopiowal katalogu (kod $Code): $From -> $To"
    }
}

try {
    New-Item -ItemType Directory -Path $Backup | Out-Null
    if (Test-Path -LiteralPath $Target -PathType Container) { Copy-DirectoryRobust $Target (Join-Path $Backup 'skills-backup') }
    if (Test-Path -LiteralPath $TargetAgents -PathType Container) { Copy-DirectoryRobust $TargetAgents (Join-Path $Backup 'agents-backup') }
    if (Test-Path -LiteralPath $ClaudeTarget) { Copy-Item -LiteralPath $ClaudeTarget -Destination (Join-Path $Backup 'CLAUDE.md') } else { New-Item -ItemType File -Path (Join-Path $Backup 'CLAUDE.md.missing') | Out-Null }
    if (Test-Path -LiteralPath $Manifest) { Copy-Item -LiteralPath $Manifest -Destination (Join-Path $Backup 'managed-skills') } else { New-Item -ItemType File -Path (Join-Path $Backup 'managed-skills.missing') | Out-Null }
    if (Test-Path -LiteralPath $PackageManifest) { Copy-Item -LiteralPath $PackageManifest -Destination (Join-Path $Backup 'package-manifest') } else { New-Item -ItemType File -Path (Join-Path $Backup 'package-manifest.missing') | Out-Null }
    Write-Host "Backup: $Backup"

    New-Item -ItemType Directory -Path $Stage | Out-Null
    New-Item -ItemType Directory -Path $AgentsStage | Out-Null
    if (Test-Path -LiteralPath $TargetAgents -PathType Container) { Copy-DirectoryRobust $TargetAgents $AgentsStage }
    foreach ($AgentFile in $AgentsToInstall) { Copy-Item -LiteralPath (Join-Path $SourceAgents $AgentFile) -Destination (Join-Path $AgentsStage $AgentFile) -Force }
    if (Test-Path -LiteralPath $Target -PathType Container) { Copy-DirectoryRobust $Target $Stage }
    foreach ($Name in $ToInstall) {
        $StageSkill = Join-Path $Stage $Name
        if (Test-Path -LiteralPath $StageSkill) { Remove-Item -LiteralPath $StageSkill -Recurse -Force }
        Copy-Item -LiteralPath (Join-Path $Source $Name) -Destination $StageSkill -Recurse
    }
    foreach ($Name in $Remove) {
        $StalePath = Join-Path $Stage $Name
        if (Test-Path -LiteralPath $StalePath -PathType Container) { Remove-Item -LiteralPath $StalePath -Recurse -Force }
    }
    $Managed = @($Previous + $Expected | Where-Object { $_ -notin $Remove } | Sort-Object -Unique)
    Set-Content -LiteralPath $ManifestStage -Value $Managed -Encoding UTF8
    Copy-Item -LiteralPath $ClaudeSource -Destination $ClaudeStage

    if (Test-Path -LiteralPath $Target) { Move-Item -LiteralPath $Target -Destination (Join-Path $Backup 'skills-original'); $OldMoved = $true }
    Move-Item -LiteralPath $Stage -Destination $Target
    $NewMoved = $true
    if (Test-Path -LiteralPath $TargetAgents -PathType Container) { Move-Item -LiteralPath $TargetAgents -Destination $AgentsOriginal; $AgentsOldMoved = $true }
    Move-Item -LiteralPath $AgentsStage -Destination $TargetAgents
    $AgentsNewMoved = $true
    Move-Item -LiteralPath $ManifestStage -Destination $Manifest -Force
    Copy-Item -LiteralPath $SourcePackageManifest -Destination $PackageManifest -Force
    Move-Item -LiteralPath $ClaudeStage -Destination $ClaudeTarget -Force
    Write-Host 'Instalacja zakonczona.'
}
catch {
    if ($NewMoved -and (Test-Path -LiteralPath $Target)) { Remove-Item -LiteralPath $Target -Recurse -Force }
    if ($AgentsNewMoved -and (Test-Path -LiteralPath $TargetAgents)) { Remove-Item -LiteralPath $TargetAgents -Recurse -Force }
    if ($AgentsOldMoved -and (Test-Path -LiteralPath $AgentsOriginal)) { Move-Item -LiteralPath $AgentsOriginal -Destination $TargetAgents }
    if ($OldMoved -and (Test-Path -LiteralPath (Join-Path $Backup 'skills-original'))) { Move-Item -LiteralPath (Join-Path $Backup 'skills-original') -Destination $Target }
    if (Test-Path -LiteralPath (Join-Path $Backup 'CLAUDE.md')) { Copy-Item -LiteralPath (Join-Path $Backup 'CLAUDE.md') -Destination $ClaudeTarget -Force }
    elseif (Test-Path -LiteralPath (Join-Path $Backup 'CLAUDE.md.missing')) { Remove-Item -LiteralPath $ClaudeTarget -Force -ErrorAction SilentlyContinue }
    if (Test-Path -LiteralPath (Join-Path $Backup 'managed-skills')) { Copy-Item -LiteralPath (Join-Path $Backup 'managed-skills') -Destination $Manifest -Force }
    elseif (Test-Path -LiteralPath (Join-Path $Backup 'managed-skills.missing')) { Remove-Item -LiteralPath $Manifest -Force -ErrorAction SilentlyContinue }
    if (Test-Path -LiteralPath (Join-Path $Backup 'package-manifest')) { Copy-Item -LiteralPath (Join-Path $Backup 'package-manifest') -Destination $PackageManifest -Force }
    elseif (Test-Path -LiteralPath (Join-Path $Backup 'package-manifest.missing')) { Remove-Item -LiteralPath $PackageManifest -Force -ErrorAction SilentlyContinue }
    throw "Instalacja nie powiodla sie. Backup: $Backup. Szczegoly: $_"
}
finally {
    if (Test-Path -LiteralPath $Stage) { Remove-Item -LiteralPath $Stage -Recurse -Force }
    if (Test-Path -LiteralPath $AgentsStage) { Remove-Item -LiteralPath $AgentsStage -Recurse -Force }
    if (Test-Path -LiteralPath $ManifestStage) { Remove-Item -LiteralPath $ManifestStage -Force }
    if (Test-Path -LiteralPath $ClaudeStage) { Remove-Item -LiteralPath $ClaudeStage -Force }
    Remove-Item -LiteralPath $Lock -Force -ErrorAction SilentlyContinue
}
,
                    '  - cgc-' + $LegacySkillName
                )
            }
            $ExistingContent = [IO.File]::ReadAllText($TargetAgent)
            $CrLf = [string][char]13 + [char]10
            $NewLine = [string][char]10
            $LegacySource = $LegacySource.Replace($CrLf, $NewLine)
            $ExistingContent = $ExistingContent.Replace($CrLf, $NewLine)
            if ($ExistingContent -cne $LegacySource) {
                throw "Conflict: unmanaged or locally modified agent '$AgentFile' already exists; it will not be overwritten."
            }
        }
    }
}
if ($Expected.Count -eq 0) { throw 'Nie znaleziono skillow do instalacji.' }

$Previous = @()
if (Test-Path -LiteralPath $Manifest) {
    if (-not (Test-Path -LiteralPath $Manifest -PathType Leaf)) { throw 'Manifest nie jest zwyklym plikiem.' }
    $Previous = @(Get-Content -LiteralPath $Manifest | Where-Object { $_ -ne '' })
}
$Seen = @{}
foreach ($Name in $Previous) {
    if ($Name -notmatch '^[A-Za-z0-9._-]+$' -or $Name -in @('.', '..')) { throw "Nieprawidlowa nazwa w manifescie: $Name" }
    if ($Seen.ContainsKey($Name)) { throw "Powtorzona nazwa w manifescie: $Name" }
    $Seen[$Name] = $true
}
foreach ($Name in $Expected) {
    $ExistingSkill = Join-Path $Target $Name
    if ((Test-Path -LiteralPath $ExistingSkill -PathType Container) -and $Name -notin $Previous) {
        $SkillFile = Join-Path $ExistingSkill 'SKILL.md'
        $IsCgcSkill = (Test-Path -LiteralPath $SkillFile -PathType Leaf) -and
            (Select-String -LiteralPath $SkillFile -SimpleMatch 'owner: CGC' -Quiet) -and
            (Select-String -LiteralPath $SkillFile -SimpleMatch 'package: claude-global-config' -Quiet)
        if (-not $IsCgcSkill) { throw "Conflict: unmanaged skill '$Name' already exists; it will not be overwritten." }
    }
}
$Stale = @($Previous | Where-Object { $_ -notin $Expected } | Sort-Object -Unique)
$Local = @()
if (Test-Path -LiteralPath $Target -PathType Container) { $Local = @(Get-ChildItem -LiteralPath $Target -Directory | ForEach-Object Name | Sort-Object) }
$Extra = @($Local | Where-Object { $_ -notin $Expected -and $_ -notin $Previous })

function Test-DirectoryEqual([string]$Left, [string]$Right) {
    if (-not (Test-Path -LiteralPath $Right -PathType Container)) { return $false }
    $A = @(Get-ChildItem -LiteralPath $Left -File -Force -Recurse | ForEach-Object { $_.FullName.Substring($Left.Length).TrimStart('\') } | Sort-Object)
    $B = @(Get-ChildItem -LiteralPath $Right -File -Force -Recurse | ForEach-Object { $_.FullName.Substring($Right.Length).TrimStart('\') } | Sort-Object)
    if (Compare-Object $A $B) { return $false }
    foreach ($Relative in $A) {
        if ((Get-FileHash -LiteralPath (Join-Path $Left $Relative) -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath (Join-Path $Right $Relative) -Algorithm SHA256).Hash) { return $false }
    }
    return $true
}

$ToInstall = @()
foreach ($Name in $Expected) {
    if (-not (Test-DirectoryEqual (Join-Path $Source $Name) (Join-Path $Target $Name))) { $ToInstall += $Name }
}
$AgentsToInstall = @()
foreach ($AgentFile in $ExpectedAgents) {
    $SourceAgent = Join-Path $SourceAgents $AgentFile
    $TargetAgent = Join-Path $TargetAgents $AgentFile
    if (-not (Test-Path -LiteralPath $TargetAgent -PathType Leaf) -or (Get-FileHash -LiteralPath $SourceAgent -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $TargetAgent -Algorithm SHA256).Hash) { $AgentsToInstall += $AgentFile }
}
$ClaudeChanged = -not (Test-Path -LiteralPath $ClaudeTarget -PathType Leaf)
if (-not $ClaudeChanged) { $ClaudeChanged = (Get-FileHash -LiteralPath $ClaudeSource -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $ClaudeTarget -Algorithm SHA256).Hash }
$ManifestChanged = -not (Test-Path -LiteralPath $Manifest -PathType Leaf)
$PackageManifestChanged = -not (Test-Path -LiteralPath $PackageManifest -PathType Leaf)
if (-not $PackageManifestChanged) { $PackageManifestChanged = (Get-FileHash -LiteralPath $SourcePackageManifest -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $PackageManifest -Algorithm SHA256).Hash }
$WouldChange = ($ToInstall.Count -gt 0 -or $AgentsToInstall.Count -gt 0 -or $ClaudeChanged -or $ManifestChanged -or $PackageManifestChanged)

Write-Host "Zrodlo: $Source"
Write-Host "Cel: $Dest"
Write-Host "Nowe lub aktualizowane skille: $(if ($ToInstall.Count) { $ToInstall -join ', ' } else { '(brak)' })"
Write-Host "Nieaktualne skille zarzadzane: $(if ($Stale.Count) { $Stale -join ', ' } else { '(brak)' })"
Write-Host "Lokalne skille spoza manifestu (zostana zachowane): $(if ($Extra.Count) { $Extra -join ', ' } else { '(brak)' })"
Write-Host "Agenci (dodanie/aktualizacja): $(if ($AgentsToInstall.Count) { $AgentsToInstall -join ', ' } else { '(brak)' })"
Write-Host "CLAUDE.md: $(if ($ClaudeChanged) { 'wymaga aktualizacji' } else { 'bez zmian' })"
if (-not (Test-Path -LiteralPath $Manifest)) { Write-Host 'Brak manifestu: istniejace skille nie beda uznawane za zarzadzane.' }
if ($Audit) { Write-Host 'AUDYT: tryb tylko do odczytu; nie wykonano zmian.'; return }

$Remove = @()
foreach ($Name in $Stale) {
    $Answer = Read-Host "Usunac nieaktualny skill '$Name'? [t/N]"
    if ($Answer -match '^(t|tak|y|yes)$') { $Remove += $Name }
}
Write-Host ''
Write-Host 'Plan:'
Write-Host "  Aktualizacja skills: $(if ($ToInstall.Count) { $ToInstall -join ', ' } else { '(brak)' })"
Write-Host "  Aktualizacja agentow: $(if ($AgentsToInstall.Count) { $AgentsToInstall -join ', ' } else { '(brak)' })"
Write-Host "  Usuwanie: $(if ($Remove.Count) { $Remove -join ', ' } else { '(brak)' })"
Write-Host "  CLAUDE.md: $(if ($ClaudeChanged) { 'aktualizacja' } else { 'bez zmian' })"
if (-not $WouldChange -and $Remove.Count -eq 0) { Write-Host 'Konfiguracja jest aktualna.'; return }
$Confirm = Read-Host 'Wykonac powyzszy plan? [t/N]'
if ($Confirm -notmatch '^(t|tak|y|yes)$') { Write-Host 'Anulowano. Nie wykonano zmian.'; return }

New-Item -ItemType Directory -Force -Path $Dest | Out-Null
$Lock = Join-Path $Dest '.claude-global-config-install.lock'
try { New-Item -ItemType Directory -Path $Lock -ErrorAction Stop | Out-Null } catch { throw "Inna instalacja moze juz dzialac (blokada: $Lock)." }
$Stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$Backup = Join-Path $Dest "backup-claude-global-config-$Stamp"
$Stage = Join-Path $Dest ".claude-global-config-stage-$Stamp"
$AgentsStage = Join-Path $Dest ".claude-global-config-agents-stage-$Stamp"
$AgentsOriginal = Join-Path $Backup 'agents-original'
$AgentsOldMoved = $false
$AgentsNewMoved = $false
$OldMoved = $false
$NewMoved = $false
$ManifestStage = Join-Path $Dest ".managed-skills-$Stamp.tmp"
$ClaudeStage = Join-Path $Dest ".CLAUDE-$Stamp.tmp"

function Copy-DirectoryRobust([string]$From, [string]$To) {
    if (-not (Test-Path -LiteralPath $From -PathType Container)) {
        throw "Brak katalogu zrodlowego kopii: $From"
    }
    New-Item -ItemType Directory -Path $To -Force | Out-Null
    $Robocopy = Get-Command 'robocopy.exe' -ErrorAction Stop
    & $Robocopy.Source $From $To /E /COPY:DAT /DCOPY:DAT /R:2 /W:1 /NFL /NDL /NJH /NJS /NP
    $Code = $LASTEXITCODE
    if ($Code -ge 8) {
        throw "Robocopy nie skopiowal katalogu (kod $Code): $From -> $To"
    }
}

try {
    New-Item -ItemType Directory -Path $Backup | Out-Null
    if (Test-Path -LiteralPath $Target -PathType Container) { Copy-DirectoryRobust $Target (Join-Path $Backup 'skills-backup') }
    if (Test-Path -LiteralPath $TargetAgents -PathType Container) { Copy-DirectoryRobust $TargetAgents (Join-Path $Backup 'agents-backup') }
    if (Test-Path -LiteralPath $ClaudeTarget) { Copy-Item -LiteralPath $ClaudeTarget -Destination (Join-Path $Backup 'CLAUDE.md') } else { New-Item -ItemType File -Path (Join-Path $Backup 'CLAUDE.md.missing') | Out-Null }
    if (Test-Path -LiteralPath $Manifest) { Copy-Item -LiteralPath $Manifest -Destination (Join-Path $Backup 'managed-skills') } else { New-Item -ItemType File -Path (Join-Path $Backup 'managed-skills.missing') | Out-Null }
    if (Test-Path -LiteralPath $PackageManifest) { Copy-Item -LiteralPath $PackageManifest -Destination (Join-Path $Backup 'package-manifest') } else { New-Item -ItemType File -Path (Join-Path $Backup 'package-manifest.missing') | Out-Null }
    Write-Host "Backup: $Backup"

    New-Item -ItemType Directory -Path $Stage | Out-Null
    New-Item -ItemType Directory -Path $AgentsStage | Out-Null
    if (Test-Path -LiteralPath $TargetAgents -PathType Container) { Copy-DirectoryRobust $TargetAgents $AgentsStage }
    foreach ($AgentFile in $AgentsToInstall) { Copy-Item -LiteralPath (Join-Path $SourceAgents $AgentFile) -Destination (Join-Path $AgentsStage $AgentFile) -Force }
    if (Test-Path -LiteralPath $Target -PathType Container) { Copy-DirectoryRobust $Target $Stage }
    foreach ($Name in $ToInstall) {
        $StageSkill = Join-Path $Stage $Name
        if (Test-Path -LiteralPath $StageSkill) { Remove-Item -LiteralPath $StageSkill -Recurse -Force }
        Copy-Item -LiteralPath (Join-Path $Source $Name) -Destination $StageSkill -Recurse
    }
    foreach ($Name in $Remove) {
        $StalePath = Join-Path $Stage $Name
        if (Test-Path -LiteralPath $StalePath -PathType Container) { Remove-Item -LiteralPath $StalePath -Recurse -Force }
    }
    $Managed = @($Previous + $Expected | Where-Object { $_ -notin $Remove } | Sort-Object -Unique)
    Set-Content -LiteralPath $ManifestStage -Value $Managed -Encoding UTF8
    Copy-Item -LiteralPath $ClaudeSource -Destination $ClaudeStage

    if (Test-Path -LiteralPath $Target) { Move-Item -LiteralPath $Target -Destination (Join-Path $Backup 'skills-original'); $OldMoved = $true }
    Move-Item -LiteralPath $Stage -Destination $Target
    $NewMoved = $true
    if (Test-Path -LiteralPath $TargetAgents -PathType Container) { Move-Item -LiteralPath $TargetAgents -Destination $AgentsOriginal; $AgentsOldMoved = $true }
    Move-Item -LiteralPath $AgentsStage -Destination $TargetAgents
    $AgentsNewMoved = $true
    Move-Item -LiteralPath $ManifestStage -Destination $Manifest -Force
    Copy-Item -LiteralPath $SourcePackageManifest -Destination $PackageManifest -Force
    Move-Item -LiteralPath $ClaudeStage -Destination $ClaudeTarget -Force
    Write-Host 'Instalacja zakonczona.'
}
catch {
    if ($NewMoved -and (Test-Path -LiteralPath $Target)) { Remove-Item -LiteralPath $Target -Recurse -Force }
    if ($AgentsNewMoved -and (Test-Path -LiteralPath $TargetAgents)) { Remove-Item -LiteralPath $TargetAgents -Recurse -Force }
    if ($AgentsOldMoved -and (Test-Path -LiteralPath $AgentsOriginal)) { Move-Item -LiteralPath $AgentsOriginal -Destination $TargetAgents }
    if ($OldMoved -and (Test-Path -LiteralPath (Join-Path $Backup 'skills-original'))) { Move-Item -LiteralPath (Join-Path $Backup 'skills-original') -Destination $Target }
    if (Test-Path -LiteralPath (Join-Path $Backup 'CLAUDE.md')) { Copy-Item -LiteralPath (Join-Path $Backup 'CLAUDE.md') -Destination $ClaudeTarget -Force }
    elseif (Test-Path -LiteralPath (Join-Path $Backup 'CLAUDE.md.missing')) { Remove-Item -LiteralPath $ClaudeTarget -Force -ErrorAction SilentlyContinue }
    if (Test-Path -LiteralPath (Join-Path $Backup 'managed-skills')) { Copy-Item -LiteralPath (Join-Path $Backup 'managed-skills') -Destination $Manifest -Force }
    elseif (Test-Path -LiteralPath (Join-Path $Backup 'managed-skills.missing')) { Remove-Item -LiteralPath $Manifest -Force -ErrorAction SilentlyContinue }
    if (Test-Path -LiteralPath (Join-Path $Backup 'package-manifest')) { Copy-Item -LiteralPath (Join-Path $Backup 'package-manifest') -Destination $PackageManifest -Force }
    elseif (Test-Path -LiteralPath (Join-Path $Backup 'package-manifest.missing')) { Remove-Item -LiteralPath $PackageManifest -Force -ErrorAction SilentlyContinue }
    throw "Instalacja nie powiodla sie. Backup: $Backup. Szczegoly: $_"
}
finally {
    if (Test-Path -LiteralPath $Stage) { Remove-Item -LiteralPath $Stage -Recurse -Force }
    if (Test-Path -LiteralPath $AgentsStage) { Remove-Item -LiteralPath $AgentsStage -Recurse -Force }
    if (Test-Path -LiteralPath $ManifestStage) { Remove-Item -LiteralPath $ManifestStage -Force }
    if (Test-Path -LiteralPath $ClaudeStage) { Remove-Item -LiteralPath $ClaudeStage -Force }
    Remove-Item -LiteralPath $Lock -Force -ErrorAction SilentlyContinue
}
