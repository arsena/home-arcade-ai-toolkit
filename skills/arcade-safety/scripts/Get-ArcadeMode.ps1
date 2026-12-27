<#
.SYNOPSIS
  READ ONLY. Shows what the owner allows the agent to do. Run this before anything else.
#>
param([string]$BackupRoot = $env:ARCADE_BACKUP_ROOT)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'ArcadeKit.psm1') -Force
try {
    if (-not $BackupRoot) {
        $found = @(Find-ArcadeBackupRoot)
        if ($found.Count -eq 0) { Write-Output 'Mode: Look only. No setup was found. The owner can run SETUP.cmd, or tell you where their backup folder is.'; exit 0 }
        if ($found.Count -gt 1) { throw "More than one setup was found. Ask the owner which backup folder is used: $($found -join '; ')" }
        $BackupRoot = $found[0]
    }
    $BackupRoot = Resolve-BackupRoot $BackupRoot
    $mode = Get-ArcadeMode $BackupRoot
    Write-Output "Mode: $($mode.name)"
    if ($mode.note) { Write-Output $mode.note }
    foreach ($folder in $mode.folders) { Write-Output "Allowed folder: $folder" }
    if ($mode.until) { Write-Output "Until: $($mode.until), then Look only" }
    if ($mode.originalDrives.Count) { Write-Output "Drives that came with the arcade: $($mode.originalDrives -join ' ')" }
    Write-Output "Backup folder: $BackupRoot"
    exit 0
}
catch { Write-Output "STOPPED: $($_.Exception.Message)"; exit 1 }
