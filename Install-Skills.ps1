[CmdletBinding()]
param(
    [string]$RepoRoot = $PSScriptRoot,
    [string]$CodexSkillsRoot = (Join-Path $env:USERPROFILE '.codex\skills'),
    [string]$AgentsSkillsRoot = (Join-Path $env:USERPROFILE '.agents\skills'),
    [switch]$UpdateExisting
)

$ErrorActionPreference = 'Stop'

$skillsSource = Join-Path $RepoRoot 'skills'
if (-not (Test-Path -LiteralPath $skillsSource -PathType Container)) {
    throw "Skills folder not found: $skillsSource"
}

$installed = [System.Collections.Generic.List[string]]::new()
$skipped = [System.Collections.Generic.List[string]]::new()
$updated = [System.Collections.Generic.List[string]]::new()

foreach ($source in Get-ChildItem -LiteralPath $skillsSource -Directory) {
    $targetRoot = if ($source.Name -like 'solidworks-*' -or $source.Name -eq 'engineering-rnd-orchestrator') { $AgentsSkillsRoot } else { $CodexSkillsRoot }
    New-Item -ItemType Directory -Force -Path $targetRoot | Out-Null
    $target = Join-Path $targetRoot $source.Name
    if (Test-Path -LiteralPath $target) {
        if (-not $UpdateExisting) {
            $skipped.Add($source.Name)
            continue
        }
        $resolvedRoot = (Resolve-Path -LiteralPath $targetRoot).Path.TrimEnd('\') + '\'
        $resolvedTarget = (Resolve-Path -LiteralPath $target).Path
        if (-not $resolvedTarget.StartsWith($resolvedRoot, [StringComparison]::OrdinalIgnoreCase)) {
            throw "Target outside skill root: $resolvedTarget"
        }
        if ((Get-Item -LiteralPath $target -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "Linked skill folder requires manual review: $target"
        }
        $backupRoot = Join-Path $env:USERPROFILE ('skill-backups\' + [Guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $backupRoot -Force | Out-Null
        Move-Item -LiteralPath $resolvedTarget -Destination (Join-Path $backupRoot $source.Name)
        Write-Host "Backup: $backupRoot"
        Copy-Item -LiteralPath $source.FullName -Destination $targetRoot -Recurse
        $updated.Add($source.Name)
    } else {
        Copy-Item -LiteralPath $source.FullName -Destination $targetRoot -Recurse
        $installed.Add($source.Name)
    }
}

Write-Host "Installed: $($installed -join ', ')"
Write-Host "Updated:   $($updated -join ', ')"
Write-Host "Skipped (already present): $($skipped -join ', ')"
Write-Host "Codex skills target: $CodexSkillsRoot"
Write-Host "Agents skills target: $AgentsSkillsRoot"
