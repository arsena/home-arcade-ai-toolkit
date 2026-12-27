<#
.SYNOPSIS
  Records how the arcade is set up right now, as a starting point for later checks.
.DESCRIPTION
  Reads LaunchBox data, the settings folders you list, startup items, scheduled tasks, programs,
  drives and screens. Writes one file to the backup folder. It is a record, not a backup.
.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File Save-ArcadeBaseline.ps1 -LaunchBox "C:\LaunchBox" -Folder "D:\MAME|C:\LEDBlinky" -BackupRoot "P:\Arcade-Backups" -Name "as delivered"
#>
param(
    [string]$LaunchBox,
    # Settings folders to include, separated by |
    [string[]]$Folder,
    [string]$BackupRoot = $env:ARCADE_BACKUP_ROOT,
    [string]$Name = 'starting point'
)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'ArcadeKit.psm1') -Force
try {
    $LaunchBox = Resolve-LaunchBox $LaunchBox
    $BackupRoot = Resolve-BackupRoot $BackupRoot $LaunchBox
    $folders = @(Split-PathList $Folder)
    $files = @(Get-AuditFile $LaunchBox $folders)
    $windows = Get-WindowsState
    $target = Join-Path (Get-AuditFolder $BackupRoot) 'Baselines'
    if (-not (Test-Path -LiteralPath $target)) { New-Item -ItemType Directory -Path $target -Force | Out-Null }
    $path = Join-Path $target ('baseline_' + (Get-Date -Format 'yyyy-MM-dd_HHmmss') + '.json')
    if (Test-Path -LiteralPath $path) { throw 'A starting point was saved this very second. Try again.' }
    Write-Json ([pscustomobject]@{
            name = $Name; saved = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); launchBox = $LaunchBox; folders = $folders
            files = $files; windows = $windows.parts; notChecked = @($windows.notChecked)
        }) $path
    Add-ArcadeLog -BackupRoot $BackupRoot -Kind 'baseline' -What "Saved a starting point: $Name" -Where $path -Basis 'recorded by the toolkit'
    Write-Output "Saved a starting point with $($files.Count) files: $path"
    foreach ($problem in @($windows.notChecked)) { Write-Output "NOT RECORDED: $problem" }
    exit 0
}
catch { Write-Output "STOPPED: $($_.Exception.Message)"; exit 1 }
