$ErrorActionPreference = 'Stop'
git -C $PSScriptRoot pull --ff-only
if ($LASTEXITCODE -ne 0) { throw 'git pull failed; update was not installed.' }
& (Join-Path $PSScriptRoot 'install.ps1')
