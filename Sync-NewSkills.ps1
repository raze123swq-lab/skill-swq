[CmdletBinding()]
param(
    [string]$RepoRoot = $PSScriptRoot,
    [string[]]$SourceRoots = @((Join-Path $env:USERPROFILE '.codex/skills'), (Join-Path $env:USERPROFILE '.agents/skills')),
    [switch]$Push
)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath (Join-Path $RepoRoot '.git'))) { throw 'RepoRoot must be a Git checkout.' }
$destination = Join-Path $RepoRoot 'skills'
New-Item -ItemType Directory -Path $destination -Force | Out-Null

if ($Push) {
    git -C $RepoRoot pull --ff-only
    if ($LASTEXITCODE -ne 0) { throw 'Git pull failed; no files changed.' }
}

$added = [System.Collections.Generic.List[string]]::new()
foreach ($root in $SourceRoots) {
    if (-not (Test-Path -LiteralPath $root)) { continue }
    foreach ($skill in Get-ChildItem -LiteralPath $root -Directory) {
        if ($skill.Name.StartsWith('.')) { continue }
        if ($skill.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
        if (-not (Test-Path -LiteralPath (Join-Path $skill.FullName 'SKILL.md'))) { continue }
        $target = Join-Path $destination $skill.Name
        if (Test-Path -LiteralPath $target) { continue }
        Copy-Item -LiteralPath $skill.FullName -Destination $target -Recurse
        Get-ChildItem -LiteralPath $target -Recurse -Force | Where-Object {
            $_.Name -eq '.env' -or $_.Name -eq '__pycache__' -or $_.Name -eq '.git'
        } | Sort-Object FullName -Descending | Remove-Item -Recurse -Force
        $added.Add($skill.Name)
    }
}

if ($added.Count -eq 0) { Write-Host 'No new skills.'; exit 0 }
foreach ($name in $added) { git -C $RepoRoot add --sparse -- "skills/$name" }
if ($LASTEXITCODE -ne 0) { throw 'Git add failed.' }
git -C $RepoRoot commit -m ('Add skills: ' + ($added -join ', '))
if ($LASTEXITCODE -ne 0) { throw 'Git commit failed.' }
if ($Push) {
    git -C $RepoRoot push
    if ($LASTEXITCODE -ne 0) { throw 'Git push failed; local commit remains available.' }
}
Write-Host ('Added: ' + ($added -join ', '))
