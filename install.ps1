param(
    [switch]$Audit,
    [switch]$Sync,
    [switch]$Yes,
    [switch]$Prune
)
$ErrorActionPreference = 'Stop'
$Root = $PSScriptRoot
$Dest = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $HOME '.claude' }
$Source = Join-Path $Root '.claude\skills'
$Target = Join-Path $Dest 'skills'
$Manifest = Join-Path $Dest '.claude-global-config-managed-skills'
$ClaudeSource = Join-Path $Root 'CLAUDE.md'

if (-not (Test-Path -LiteralPath $Source -PathType Container)) { throw "Brak źródłowego katalogu: $Source" }
if (-not (Test-Path -LiteralPath $ClaudeSource -PathType Leaf)) { throw 'Brak CLAUDE.md.' }

$Expected = @(Get-ChildItem -LiteralPath $Source -Directory | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') } | ForEach-Object Name | Sort-Object -Unique)
if ($Expected.Count -eq 0) { throw 'Brak skillów w repozytorium.' }

$Previous = @()
if (Test-Path -LiteralPath $Manifest -PathType Leaf) {
    $Previous = @(Get-Content -LiteralPath $Manifest | Where-Object { $_ -ne '' })
    foreach ($Name in $Previous) {
        if ($Name -in @('.', '..') -or $Name.Contains('/') -or $Name.Contains('\')) {
            throw "Nieprawidłowy wpis w manifeście: $Name"
        }
    }
}
$Stale = @($Previous | Where-Object { $_ -notin $Expected } | Sort-Object -Unique)

$Local = @()
if (Test-Path -LiteralPath $Target -PathType Container) {
    $Local = @(Get-ChildItem -LiteralPath $Target -Directory | ForEach-Object Name | Sort-Object)
}
$Extra = @($Local | Where-Object { $_ -notin $Expected -and $_ -notin $Previous })

function Test-DirectoryEqual([string]$Left, [string]$Right) {
    if (-not (Test-Path -LiteralPath $Right -PathType Container)) { return $false }
    $LeftFiles = @(Get-ChildItem -LiteralPath $Left -Force -File -Recurse | ForEach-Object { $_.FullName.Substring($Left.Length).TrimStart('\') } | Sort-Object)
    $RightFiles = @(Get-ChildItem -LiteralPath $Right -Force -File -Recurse | ForEach-Object { $_.FullName.Substring($Right.Length).TrimStart('\') } | Sort-Object)
    if (Compare-Object $LeftFiles $RightFiles) { return $false }
    foreach ($Relative in $LeftFiles) {
        $A = (Get-FileHash -LiteralPath (Join-Path $Left $Relative) -Algorithm SHA256).Hash
        $B = (Get-FileHash -LiteralPath (Join-Path $Right $Relative) -Algorithm SHA256).Hash
        if ($A -ne $B) { return $false }
    }
    return $true
}

$Changed = $false
$ClaudeTarget = Join-Path $Dest 'CLAUDE.md'
if (-not (Test-Path -LiteralPath $ClaudeTarget -PathType Leaf)) { $Changed = $true }
elseif ((Get-FileHash -LiteralPath $ClaudeSource -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $ClaudeTarget -Algorithm SHA256).Hash) { $Changed = $true }
foreach ($Name in $Expected) {
    if (-not (Test-DirectoryEqual (Join-Path $Source $Name) (Join-Path $Target $Name))) { $Changed = $true }
}
if (-not (Test-Path -LiteralPath $Manifest -PathType Leaf)) { $Changed = $true }
if ($Prune -and $Stale.Count -gt 0) { $Changed = $true }

Write-Host "Źródło: $Source"
Write-Host "Cel: $Target"
Write-Host "Skille repo: $($Expected -join ', ')"
Write-Host "Skille zarządzane wcześniej: $(if ($Previous.Count) { $Previous -join ', ' } else { '(brak manifestu)' })"
Write-Host "Nieaktualne skille zarządzane: $(if ($Stale.Count) { $Stale -join ', ' } else { '(brak)' })"
Write-Host "Nieznane/lokalne skille (zostaną zachowane): $(if ($Extra.Count) { $Extra -join ', ' } else { '(brak)' })"
if (-not (Test-Path -LiteralPath $Manifest -PathType Leaf)) {
    Write-Warning 'Brak manifestu. Starsze instalacje nie są automatycznie uznawane za zarządzane.'
}

if ($Audit) {
    if ($Prune -and $Stale.Count -gt 0) { Write-Host "AUDYT: -Prune usunąłby: $($Stale -join ', ')" }
    elseif ($Stale.Count -gt 0) { Write-Host 'AUDYT: wykryto nieaktualne skille; użyj -Audit -Prune, aby zobaczyć zakres czyszczenia.' }
    elseif (-not $Changed) { Write-Host 'AUDYT: konfiguracja jest zgodna.' }
    else { Write-Host 'AUDYT: wykryto brakujące lub różniące się pliki zarządzane.' }
    exit 0
}
if (-not $Changed) { Write-Host 'Brak zmian — instalacja nie jest potrzebna.'; exit 0 }

$Stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$Backup = Join-Path $Dest "backup-claude-global-config-$Stamp"
if ((Test-Path -LiteralPath $Target) -or (Test-Path -LiteralPath $ClaudeTarget) -or (Test-Path -LiteralPath $Manifest)) {
    New-Item -ItemType Directory -Force -Path $Backup | Out-Null
    if (Test-Path -LiteralPath $Target) { Copy-Item -LiteralPath $Target -Destination (Join-Path $Backup 'skills') -Recurse }
    if (Test-Path -LiteralPath $ClaudeTarget) { Copy-Item -LiteralPath $ClaudeTarget -Destination (Join-Path $Backup 'CLAUDE.md') }
    if (Test-Path -LiteralPath $Manifest) { Copy-Item -LiteralPath $Manifest -Destination (Join-Path $Backup 'managed-skills') }
    Write-Host "Backup: $Backup"
}

New-Item -ItemType Directory -Force -Path $Target | Out-Null
foreach ($Name in $Expected) {
    $SkillSource = Join-Path $Source $Name
    $SkillTarget = Join-Path $Target $Name
    if (Test-Path -LiteralPath $SkillTarget) { Remove-Item -LiteralPath $SkillTarget -Recurse -Force }
    Copy-Item -LiteralPath $SkillSource -Destination $SkillTarget -Recurse
    Write-Host "Zainstalowano/zaaktualizowano skill: $Name"
}
if ($Prune) {
    foreach ($Name in $Stale) {
        $SkillTarget = Join-Path $Target $Name
        if (Test-Path -LiteralPath $SkillTarget -PathType Container) {
            Remove-Item -LiteralPath $SkillTarget -Recurse -Force
            Write-Host "Usunięto nieaktualny skill zarządzany: $Name"
        }
    }
    Set-Content -LiteralPath $Manifest -Value $Expected -Encoding utf8
}
else {
    $Managed = @($Previous + $Expected | Sort-Object -Unique)
    Set-Content -LiteralPath $Manifest -Value $Managed -Encoding utf8
}
Copy-Item -LiteralPath $ClaudeSource -Destination $ClaudeTarget -Force
Write-Host "Zainstalowano: $ClaudeTarget"
Write-Host "Manifest zarządzanych skilli: $Manifest"
Write-Host 'Lokalne skille spoza manifestu pozostawiono bez zmian.'
Write-Host 'Gotowe. Uruchom nową sesję Claude Code.'
