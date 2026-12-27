<#
.SYNOPSIS
  READ ONLY. Shows the audit log in order: toolkit changes, undos, Windows settings and logged changes.
#>
param(
    [string]$BackupRoot = $env:ARCADE_BACKUP_ROOT,
    # Show only entries that mention this text.
    [string]$Find
)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'ArcadeKit.psm1') -Force
try {
    $BackupRoot = Resolve-BackupRoot $BackupRoot
    $shown = 0
    foreach ($entry in @(Read-ArcadeLog $BackupRoot)) {
        $text = @(Format-ArcadeLogEntry $entry) -join "`n"
        if ($Find -and $text.IndexOf($Find, [StringComparison]::OrdinalIgnoreCase) -lt 0) { continue }
        Write-Output $text
        $shown++
    }
    Write-Output "$shown log entries."
    exit 0
}
catch { Write-Output "STOPPED: $($_.Exception.Message)"; exit 1 }
