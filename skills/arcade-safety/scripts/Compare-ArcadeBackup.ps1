<#
.SYNOPSIS
  READ ONLY. Lists what is different on the arcade now compared with a toolkit backup.
.DESCRIPTION
  Works with backups made by Backup-LaunchBoxData.ps1 and Backup-ArcadeSettings.ps1.
  Use it after an update to see which files the update replaced, removed or added.
.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File Compare-ArcadeBackup.ps1 -Backup "P:\Arcade-Backups\LaunchBox-Data\2026-01-31_120000" -LaunchBox "C:\LaunchBox"
#>
param(
    [Parameter(Mandatory = $true)][string]$Backup,
    [string]$LaunchBox,
    # The most files to list for each kind of difference.
    [int]$Show = 40
)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'ArcadeKit.psm1') -Force
try {
    Assert-FullPath $Backup
    $marker = Join-Path $Backup 'arcade-backup.json'
    if (-not (Test-Path -LiteralPath $marker)) { throw "This is not a toolkit backup folder: $Backup" }
    $info = Read-Json $marker
    $isLaunchBox = $info.kind -like 'LaunchBox-*'

    $roots = @{}
    if ($isLaunchBox) { $data = Join-Path (Resolve-LaunchBox $LaunchBox) 'Data' }
    else {
        $list = Join-Path $Backup 'WHERE-THESE-CAME-FROM.txt'
        if (-not (Test-Path -LiteralPath $list)) { throw 'The list of original folders is missing from this backup.' }
        foreach ($line in [IO.File]::ReadAllLines($list)) {
            if ($line -match '^(\d+) = (.+)$') { $roots[$Matches[1]] = $Matches[2] }
        }
    }

    $changed = @(); $missing = @(); $added = @(); $known = @{}
    foreach ($file in @($info.files)) {
        if ($isLaunchBox) { $path = Join-Path $data $file.path }
        else {
            # Paths look like 01_MAME\cfg\game.cfg, and 01 names the original folder.
            $parts = $file.path -split '[\\/]', 2
            $number = ($parts[0] -split '_', 2)[0]
            if (-not $roots.ContainsKey($number)) { throw "The backup does not say where $($file.path) came from." }
            $path = Join-Path $roots[$number] $parts[1]
        }
        $known[$path] = $true
        $now = Get-HashOrNull $path
        if (-not $now) { $missing += $path }
        elseif ($now -ne $file.sha256) { $changed += $path }
    }
    if ($isLaunchBox) {
        $added = @(Get-ChildItem -LiteralPath $data -Recurse -File -Force | Where-Object { -not $known.ContainsKey($_.FullName) } | ForEach-Object { $_.FullName })
    }

    Write-Output "Compared with the backup from $($info.created)"
    foreach ($group in @(@('Different now', $changed), @('Gone now', $missing), @('New since the backup', $added))) {
        $paths = @($group[1])
        Write-Output ''
        Write-Output "$($group[0]): $($paths.Count)"
        $paths | Select-Object -First $Show | ForEach-Object { Write-Output "  $_" }
        if ($paths.Count -gt $Show) { Write-Output "  ...and $($paths.Count - $Show) more. Use -Show to list them." }
    }
    Write-Output ''
    if (-not $isLaunchBox) { Write-Output 'New files are not listed for settings backups.' }
    Write-Output 'Normal play changes some files too, so a difference is not always the update. Nothing was changed.'
    exit 0
}
catch { Write-Output "STOPPED: $($_.Exception.Message)"; exit 1 }
