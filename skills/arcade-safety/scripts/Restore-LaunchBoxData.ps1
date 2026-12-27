<#
.SYNOPSIS
  Replaces damaged LaunchBox data files with good copies. Only shows the plan unless -Apply is given.
.DESCRIPTION
  With no -File, it picks only the files that are damaged now. Healthy files are left alone.
  Every replacement is a tracked change, so it can be undone.
.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File Restore-LaunchBoxData.ps1 -LaunchBox "C:\LaunchBox" -BackupRoot "P:\Arcade-Backups" -From "P:\Arcade-Backups\LaunchBox-Data\2026-01-31_120000\files"
#>
param(
    [string]$LaunchBox,
    [string]$BackupRoot = $env:ARCADE_BACKUP_ROOT,
    # A folder that holds good copies, laid out like LaunchBox's Data folder.
    [Parameter(Mandatory = $true)][string]$From,
    # Files to restore, relative to Data, separated by |
    [string[]]$File,
    [switch]$Apply
)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'ArcadeKit.psm1') -Force
try {
    $LaunchBox = Resolve-LaunchBox $LaunchBox
    $BackupRoot = Resolve-BackupRoot $BackupRoot $LaunchBox
    Assert-FullPath $From
    $From = [IO.Path]::GetFullPath($From).TrimEnd('\', '/')
    $data = Join-Path $LaunchBox 'Data'
    $names = @(Split-PathList $File)
    if ($names.Count -eq 0) {
        $names = @(Get-ChildItem -LiteralPath $data -Recurse -File -Filter '*.xml' |
                Where-Object { Get-FileProblem $_.FullName } |
                ForEach-Object { $_.FullName.Substring($data.Length).TrimStart('\', '/') })
        foreach ($top in Get-ChildItem -LiteralPath $From -File -Filter '*.xml') {
            if (-not (Test-Path -LiteralPath (Join-Path $data $top.Name))) {
                Write-Output "NOTE: $($top.Name) is in the backup but missing from LaunchBox. Name it with -File to restore it."
            }
        }
    }
    if ($names.Count -eq 0) { Write-Output 'No damaged files were found, so there is nothing to restore.'; exit 0 }

    $existing = @(); $new = @(); $steps = @()
    foreach ($name in $names) {
        $source = [IO.Path]::GetFullPath((Join-Path $From $name))
        $target = [IO.Path]::GetFullPath((Join-Path $data $name))
        if (-not (Test-IsInside $source $From) -or -not (Test-IsInside $target $data)) { throw "Refused: $name points outside the Data folder." }
        if (-not (Test-Path -LiteralPath $source -PathType Leaf)) { throw "The backup has no copy of $name. Try another backup. Nothing was changed." }
        $problem = Get-FileProblem $source
        if ($problem) { throw "The backup copy of $name is also damaged ($problem). Try another backup. Nothing was changed." }
        $was = 'missing now'
        if (Test-Path -LiteralPath $target -PathType Leaf) {
            $existing += $target
            $was = Get-FileProblem $target
            if (-not $was) { $was = 'healthy now' }
        }
        else { $new += $target }
        Write-Output "$name  ($was)  <- copy from $((Get-Item -LiteralPath $source).LastWriteTime.ToString('yyyy-MM-dd HH:mm'))"
        $steps += [pscustomobject]@{ Source = $source; Target = $target }
    }
    if (-not $Apply) {
        Write-Output 'This is only the plan. Nothing was changed. Changes made in LaunchBox after those dates may need redoing. Add -Apply to do it.'
        exit 0
    }
    $folder = New-ArcadeChange $BackupRoot 'Restore LaunchBox data' $existing $new $null
    try {
        foreach ($step in $steps) { [void](Copy-Verified $step.Source $step.Target) }
        $bad = @(Complete-ArcadeChangeRecord $folder | Where-Object { $_.Problem -or $_.State -eq 'MISSING' })
        if ($bad.Count -gt 0) { throw 'a restored file did not pass its check' }
    }
    catch { throw "The restore did not finish: $($_.Exception.Message). Undo it with UNDO.cmd in $folder" }
    Write-Output "Restored and checked $($steps.Count) file(s). Undo: $(Join-Path $folder 'UNDO.cmd')"
    exit 0
}
catch { Write-Output "STOPPED: $($_.Exception.Message)"; exit 1 }
