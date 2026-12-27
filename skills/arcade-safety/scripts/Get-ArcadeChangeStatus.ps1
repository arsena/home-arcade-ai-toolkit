<#
.SYNOPSIS
  READ ONLY. Shows whether each tracked change is still in place, for example after an update.
.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File Get-ArcadeChangeStatus.ps1 -BackupRoot "P:\Arcade-Backups"
#>
param([string]$BackupRoot = $env:ARCADE_BACKUP_ROOT)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'ArcadeKit.psm1') -Force
try {
    $BackupRoot = Resolve-BackupRoot $BackupRoot
    $changes = Join-Path $BackupRoot 'Changes'
    $folders = @()
    if (Test-Path -LiteralPath $changes) { $folders = @(Get-ChildItem -LiteralPath $changes -Directory | Sort-Object Name) }
    if ($folders.Count -eq 0) { Write-Output 'No tracked changes were found.'; exit 0 }

    $lost = 0
    foreach ($folder in $folders) {
        try { $change = Read-ArcadeChange $folder.FullName }
        catch { Write-Output "NOT CHECKED: $($folder.Name): $($_.Exception.Message)"; continue }
        $undone = @(Get-ChildItem -LiteralPath $folder.FullName -Directory -Filter 'before-undo-*').Count -gt 0
        Write-Output ''
        Write-Output "$($folder.Name): $($change.reason)"
        foreach ($file in @($change.files)) {
            $now = Get-HashOrNull $file.path
            if (-not $change.completed) { $state = 'never finished, so it cannot be judged' }
            elseif ($now -eq $file.after) { $state = 'still in place' }
            elseif ($undone -and $now -eq $file.before) { $state = 'undone on purpose with the undo tool' }
            elseif (-not $now) { $state = 'LOST: the file is gone'; $lost++ }
            elseif ($now -eq $file.before) { $state = 'LOST: back to how it was before this change'; $lost++ }
            else { $state = 'CHECK: something changed the file since, so the edit may or may not still be there'; $lost++ }
            Write-Output "  $state  $($file.path)"
        }
    }
    Write-Output ''
    Write-Output "$($folders.Count) change(s) checked, $lost file(s) to look at. Nothing was changed."
    Write-Output 'Edits made without the toolkit are not listed here.'
    exit 0
}
catch { Write-Output "STOPPED: $($_.Exception.Message)"; exit 1 }
