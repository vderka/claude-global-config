$ErrorActionPreference = 'Stop'
$Root = $PSScriptRoot
$Dest = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $HOME '.claude' }
$Source = Join-Path $Root '.claude\skills'

if (-not (Test-Path -LiteralPath $Source -PathType Container)) {
    throw "Nie znaleziono katalogu skills: $Source"
}

Get-ChildItem -LiteralPath $Source -Directory | ForEach-Object {
    $SkillDir = $_.FullName
    $SkillFile = Join-Path $SkillDir 'SKILL.md'
    if (Test-Path -LiteralPath $SkillFile -PathType Leaf) {
        $Target = Join-Path (Join-Path $Dest 'skills') $_.Name
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Target) | Out-Null
        if (Test-Path -LiteralPath $Target) {
            $Stamp = Get-Date -Format 'yyyyMMddHHmmss'
            $Backup = "$Target.backup.$Stamp"
            Copy-Item -LiteralPath $Target -Destination $Backup -Recurse
            Write-Host "Backup: $Backup"
        }
        Copy-Item -LiteralPath $SkillDir -Destination $Target -Recurse -Force
        Write-Host "Installed: $Target"
    }
}

Write-Host "`nSkills installed in: $(Join-Path $Dest 'skills')"
Write-Host "Uruchom ponownie Claude Code lub rozpocznij nową sesję."
