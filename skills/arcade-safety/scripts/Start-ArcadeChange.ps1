<#
.SYNOPSIS
  Run this BEFORE editing any file. Saves checked copies and makes an UNDO.cmd the owner can double-click.
.DESCRIPTION
  Works only within the access mode the owner chose in setup. Refuses folders, links, Windows files, and any work while Big Box, LaunchBox or a named program is open.
.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File Start-ArcadeChange.ps1 -BackupRoot "P:\Arcade-Backups" -Reason "Fix buttons in one game" -Path "D:\MAME\cfg\game.cfg" -MustBeClosed "mame|mame64"
#>
param(
    [string]$BackupRoot = $env:ARCADE_BACKUP_ROOT,
    [Parameter(Mandatory = $true)][string]$Reason,
    # Files that exist and will be edited. Separate with |
    [string[]]$Path,
    # Files that do not exist yet and will be created. Separate with |
    [string[]]$NewPath,
    # Other programs that must be closed, such as the emulator. Separate with |
    [string[]]$MustBeClosed
)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'ArcadeKit.psm1') -Force
try {
    $BackupRoot = Resolve-BackupRoot $BackupRoot
    $folder = New-ArcadeChange $BackupRoot $Reason $Path $NewPath $MustBeClosed
    Write-Output "Saved and checked. Change folder: $folder"
    $original = @((Get-ArcadeMode $BackupRoot).originalDrives)
    foreach ($p in @(Split-PathList $NewPath)) {
        if ($original -contains $p.Substring(0, 1)) { Write-Output "NOTE: $p is a new file on a drive that came with the arcade. Go on only if the owner agreed to that." }
    }
    Write-Output 'Edit only the files you listed, then run Complete-ArcadeChange.ps1 with this folder.'
    Write-Output "To undo at any time, the owner can double-click UNDO.cmd in that folder."
    exit 0
}
catch { Write-Output "STOPPED, so do not edit anything: $($_.Exception.Message)"; exit 1 }
