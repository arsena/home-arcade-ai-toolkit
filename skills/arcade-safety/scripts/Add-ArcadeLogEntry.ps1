<#
.SYNOPSIS
  Adds one entry to the audit log, for changes the toolkit does not track by itself.
.DESCRIPTION
  Use it for Windows settings, installed programs, maker updates, and changes the owner made by hand.
  Writes only to the backup folder.
.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File Add-ArcadeLogEntry.ps1 -BackupRoot "P:\Arcade-Backups" -Kind windows-setting -What "Screen scaling" -Before "125%" -After "100%" -Undo "Settings > System > Display" -Basis "done with the owner"
#>
param(
    [string]$BackupRoot = $env:ARCADE_BACKUP_ROOT,
    [Parameter(Mandatory = $true)][ValidateSet('windows-setting', 'program', 'drive', 'manual-change', 'maker-update', 'note')][string]$Kind,
    [Parameter(Mandatory = $true)][string]$What,
    # The files, or the names shown by the audit scripts, separated by |
    [string[]]$Where,
    [string]$Before, [string]$After, [string]$Undo,
    # How this is known: "done with the owner", "owner confirmed", "owner remembers", "guess from file dates"
    [Parameter(Mandatory = $true)][string]$Basis,
    # When it happened, if that was earlier. For example 2026-01-31, or "around March 2026"
    [string]$Happened
)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'ArcadeKit.psm1') -Force
try {
    $BackupRoot = Resolve-BackupRoot $BackupRoot
    Add-ArcadeLog -BackupRoot $BackupRoot -Kind $Kind -What $What -Where @(Split-PathList $Where) -Before $Before -After $After -Undo $Undo -Basis $Basis -Happened $Happened
    Write-Output "Added to $(Join-Path (Get-AuditFolder $BackupRoot) 'AUDIT-LOG.txt')"
    exit 0
}
catch { Write-Output "STOPPED: $($_.Exception.Message)"; exit 1 }
