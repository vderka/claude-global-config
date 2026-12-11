param([switch]$Audit,[switch]$Sync,[switch]$Yes)
$ErrorActionPreference = 'Stop'
$Root = $PSScriptRoot
$Dest = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $HOME '.claude' }
$Source = Join-Path $Root '.claude\skills'
$Target = Join-Path $Dest 'skills'
$ClaudeSource = Join-Path $Root 'CLAUDE.md'
if (-not (Test-Path -LiteralPath $Source -PathType Container)) { throw "Brak źródłowego katalogu: $Source" }
if (-not (Test-Path -LiteralPath $ClaudeSource -PathType Leaf)) { throw 'Brak CLAUDE.md.' }

$Expected = @(Get-ChildItem -LiteralPath $Source -Directory | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') } | ForEach-Object Name | Sort-Object)
if ($Expected.Count -eq 0) { throw 'Brak skillów w repozytorium.' }
$Local = @()
if (Test-Path -LiteralPath $Target -PathType Container) {
    $Local = @(Get-ChildItem -LiteralPath $Target -Directory | ForEach-Object Name | Sort-Object)
}
$Extra = @($Local | Where-Object { $_ -notin $Expected })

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
if (-not (Test-Path -LiteralPath (Join-Path $Dest 'CLAUDE.md') -PathType Leaf)) { $Changed = $true }
elseif ((Get-FileHash -LiteralPath $ClaudeSource -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath (Join-Path $Dest 'CLAUDE.md') -Algorithm SHA256).Hash) { $Changed = $true }
foreach ($Name in $Expected) {
    if (-not (Test-DirectoryEqual (Join-Path $Source $Name) (Join-Path $Target $Name))) { $Changed = $true }
}

Write-Host "Źródło: $Source"
Write-Host "Cel: $Target"
Write-Host "Skille repo: $($Expected -join ', ')"
Write-Host "Dodatkowe lokalne skille (pozostaną bez zmian): $(if ($Extra.Count) { $Extra -join ', ' } else { '(brak)' })"
if ($Audit) {
    if ($Changed) { Write-Host 'AUDYT: wykryto brakujące lub różniące się pliki zarządzane.' }
    else { Write-Host 'AUDYT: konfiguracja jest zgodna.' }
    exit 0
}
if (-not $Changed) { Write-Host 'Brak zmian — instalacja nie jest potrzebna.'; exit 0 }

$Stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$Backup = Join-Path $Dest "backup-claude-global-config-$Stamp"
if ((Test-Path -LiteralPath $Target) -or (Test-Path -LiteralPath (Join-Path $Dest 'CLAUDE.md'))) {
    New-Item -ItemType Directory -Force -Path $Backup | Out-Null
    if (Test-Path -LiteralPath $Target) { Copy-Item -LiteralPath $Target -Destination (Join-Path $Backup 'skills') -Recurse }
    if (Test-Path -LiteralPath (Join-Path $Dest 'CLAUDE.md')) { Copy-Item -LiteralPath (Join-Path $Dest 'CLAUDE.md') -Destination (Join-Path $Backup 'CLAUDE.md') }
    Write-Host "Backup: $Backup"
}
New-Item -ItemType Directory -Force -Path $Target | Out-Null
foreach ($Name in $Expected) {
    $SkillSource = Join-Path $Source $Name
    $SkillTarget = Join-Path $Target $Name
    if (Test-Path -LiteralPath $SkillTarget) { Remove-Item -LiteralPath $SkillTarget -Recurse -Force }
    Copy-Item -LiteralPath $SkillSource -Destination $SkillTarget -Recurse
    Write-Host "Zainstalowano skill: $Name"
}
Copy-Item -LiteralPath $ClaudeSource -Destination (Join-Path $Dest 'CLAUDE.md') -Force
Write-Host "Zainstalowano: $(Join-Path $Dest 'CLAUDE.md')"
Write-Host 'Dodatkowe lokalne skille pozostawiono bez zmian.'
Write-Host 'Gotowe. Uruchom nową sesję Claude Code.'
