param([switch]$Audit,[switch]$Sync,[switch]$Yes)
$ErrorActionPreference = 'Stop'
$Root = $PSScriptRoot
$Dest = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $HOME '.claude' }
$Source = Join-Path $Root '.claude\skills'; $Target = Join-Path $Dest 'skills'
if (-not (Test-Path -LiteralPath $Source -PathType Container)) { throw "Brak źródłowego katalogu: $Source" }
if (-not (Test-Path -LiteralPath (Join-Path $Root 'CLAUDE.md') -PathType Leaf)) { throw 'Brak CLAUDE.md.' }
$Expected = @(Get-ChildItem -LiteralPath $Source -Directory | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') } | ForEach-Object Name | Sort-Object)
if ($Expected.Count -eq 0) { throw 'Brak skillów w repozytorium.' }
New-Item -ItemType Directory -Force -Path $Target | Out-Null
$Local = @(Get-ChildItem -LiteralPath $Target -Directory | ForEach-Object Name | Sort-Object)
$Extra = @($Local | Where-Object { $_ -notin $Expected })
Write-Host "Źródło: $Source"; Write-Host "Cel: $Target"; Write-Host "Skille repo: $($Expected -join ', ')"
Write-Host "Dodatkowe lokalne skille: $(if ($Extra.Count) { $Extra -join ', ' } else { '(brak)' })"
if ($Audit) { if ($Extra.Count) { Write-Host 'AUDYT: znaleziono lokalne skille spoza repo.' }; exit 0 }
if ($Sync -and $Extra.Count -gt 0 -and -not $Yes) { $Answer = Read-Host 'Synchronizacja usunie powyższe dodatkowe katalogi po backupie. Kontynuować? [y/N]'; if ($Answer -notin @('y','Y')) { Write-Host 'Anulowano.'; exit 0 } }
$Stamp = Get-Date -Format 'yyyyMMdd-HHmmss'; $Backup = Join-Path $Dest "backup-claude-global-config-$Stamp"
if ((Test-Path -LiteralPath $Target) -or (Test-Path -LiteralPath (Join-Path $Dest 'CLAUDE.md'))) {
 New-Item -ItemType Directory -Force -Path $Backup | Out-Null
 if (Test-Path -LiteralPath $Target) { Copy-Item -LiteralPath $Target -Destination (Join-Path $Backup 'skills') -Recurse }
 if (Test-Path -LiteralPath (Join-Path $Dest 'CLAUDE.md')) { Copy-Item -LiteralPath (Join-Path $Dest 'CLAUDE.md') -Destination (Join-Path $Backup 'CLAUDE.md') }
 Write-Host "Backup: $Backup"
}
if ($Sync) { foreach ($Name in $Extra) { Remove-Item -LiteralPath (Join-Path $Target $Name) -Recurse -Force; Write-Host "Usunięto dodatkowy skill: $Name" } }
foreach ($Name in $Expected) {
 $SkillSource = Join-Path $Source $Name; $SkillTarget = Join-Path $Target $Name
 if (Test-Path -LiteralPath $SkillTarget) { Remove-Item -LiteralPath $SkillTarget -Recurse -Force }
 Copy-Item -LiteralPath $SkillSource -Destination $SkillTarget -Recurse
 Write-Host "Zainstalowano: $Name"
}
Copy-Item -LiteralPath (Join-Path $Root 'CLAUDE.md') -Destination (Join-Path $Dest 'CLAUDE.md') -Force
Write-Host "Zainstalowano: $(Join-Path $Dest 'CLAUDE.md')"; Write-Host 'Gotowe. Uruchom nową sesję Claude Code.'
