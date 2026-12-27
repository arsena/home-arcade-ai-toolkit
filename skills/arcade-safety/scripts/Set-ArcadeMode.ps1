<#
.SYNOPSIS
  The owner's guided setup: which drives are original, where backups go, and how much the agent may do.
.DESCRIPTION
  For the owner to answer at the keyboard. An agent must not answer it or edit its saved file.
  Anyone may use -LookOnly, because it only takes access away.
#>
param([string]$BackupRoot = $env:ARCADE_BACKUP_ROOT, [switch]$LookOnly)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'ArcadeKit.psm1') -Force
try {
    if ($LookOnly) {
        $BackupRoot = Resolve-BackupRoot $BackupRoot
        Save-ArcadeMode $BackupRoot 'look' @() '' @((Get-ArcadeMode $BackupRoot).originalDrives)
        Write-Output 'The arcade is now in Look only mode.'
        exit 0
    }
    if ([Console]::IsInputRedirected) {
        throw 'The owner has to answer setup at the keyboard. Ask them to double-click SETUP.cmd in the toolkit folder.'
    }
    [void](Invoke-ArcadeSetup { param($question) Read-Host $question })
    exit 0
}
catch { Write-Output ''; Write-Output "STOPPED: $($_.Exception.Message)"; exit 1 }
