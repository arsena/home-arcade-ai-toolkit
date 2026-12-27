<#
.SYNOPSIS
  Copies LaunchBox's Data folder (menus, playlists, settings) to a dated backup and checks every copy.
.DESCRIPTION
  Reads LaunchBox and writes only to the backup folder. Refuses to back up damaged
  files as if they were good, so bad copies never push out good ones.
  Does not cover games, artwork, themes or emulator settings.
.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File Backup-LaunchBoxData.ps1 -LaunchBox "C:\LaunchBox" -BackupRoot "P:\Arcade-Backups"
#>
param(
    [string]$LaunchBox,
    [string]$BackupRoot = $env:ARCADE_BACKUP_ROOT,
    # How many finished backups to keep. Never fewer than 3.
    [int]$Keep = 14,
    # Save the damaged state as evidence before a repair. Kept apart and never removed.
    [switch]$Evidence
)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'ArcadeKit.psm1') -Force
try {
    $LaunchBox = Resolve-LaunchBox $LaunchBox
    $BackupRoot = Resolve-BackupRoot $BackupRoot $LaunchBox
    # Reading is safe while Big Box runs: a file that changes mid-copy fails its check.
    $running = @(Get-RunningApp 'BigBox', 'LaunchBox')

    $data = Join-Path $LaunchBox 'Data'
    $files = @(Get-ChildItem -LiteralPath $data -Recurse -File -Force)
    $bad = @(foreach ($file in ($files | Where-Object { $_.Extension -eq '.xml' })) {
            $problem = Get-FileProblem $file.FullName
            if ($problem) { "$($file.Name): $problem" }
        })
    if (-not $Evidence) {
        if (-not (Test-Path -LiteralPath (Join-Path $data 'Settings.xml'))) {
            throw 'Settings.xml is missing, so this would not be a good backup. Use -Evidence to save the current state anyway.'
        }
        if ($bad.Count -gt 0) {
            throw "Damaged files were found, so this would not be a good backup. Use -Evidence to save the current state anyway. $($bad -join '; ')"
        }
    }
    $items = foreach ($file in $files) {
        [pscustomobject]@{
            FullName = $file.FullName; Length = $file.Length
            Relative = $file.FullName.Substring($data.Length).TrimStart('\', '/')
        }
    }
    $kind = 'LaunchBox-Data'; $limit = $Keep
    if ($Evidence) { $kind = 'LaunchBox-Evidence'; $limit = [int]::MaxValue }
    $parent = Join-Path $BackupRoot $kind
    $result = New-VerifiedBackup $items $parent $kind $limit

    Write-Output "Backed up and checked $($result.Count) files ($([Math]::Round($result.Bytes / 1MB, 1)) MB): $($result.Folder)"
    if ($Evidence) { Write-Output "This is a copy of the current state, with $($bad.Count) damaged files. Do not restore from it." }
    if ($running.Count) { Write-Output "NOTE: $($running -join ', ') was open, so its latest changes may not be saved yet." }
    if ($result.Removed) { Write-Output "Removed $($result.Removed) older backup(s), keeping the newest $([Math]::Max($Keep, 3))." }
    if ($result.Shrunk) { Write-Output 'WARNING: this backup is less than half the size of the last one. No old backups were removed. Find out why before trusting it.' }
    $warning = Get-SameDiskWarning $LaunchBox $BackupRoot
    if ($warning) { Write-Output "WARNING: $warning" }
    exit 0
}
catch { Write-Output "STOPPED: $($_.Exception.Message)"; exit 1 }
