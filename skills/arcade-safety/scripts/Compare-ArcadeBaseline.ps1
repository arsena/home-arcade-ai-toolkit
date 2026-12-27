<#
.SYNOPSIS
  READ ONLY. Shows what changed since a saved starting point, and which changes nobody has explained.
.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File Compare-ArcadeBaseline.ps1 -BackupRoot "P:\Arcade-Backups"
#>
param(
    [string]$BackupRoot = $env:ARCADE_BACKUP_ROOT,
    # A saved starting point. The newest one is used if this is left out.
    [string]$Baseline,
    [int]$Show = 40
)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'ArcadeKit.psm1') -Force
try {
    $BackupRoot = Resolve-BackupRoot $BackupRoot
    if (-not $Baseline) {
        $folder = Join-Path (Get-AuditFolder $BackupRoot) 'Baselines'
        $newest = $null
        if (Test-Path -LiteralPath $folder) { $newest = Get-ChildItem -LiteralPath $folder -File -Filter 'baseline_*.json' | Sort-Object Name -Descending | Select-Object -First 1 }
        if (-not $newest) { throw 'No starting point has been saved yet. Use Save-ArcadeBaseline.ps1 first.' }
        $Baseline = $newest.FullName
    }
    $old = Read-Json $Baseline
    Write-Output "Compared with `"$($old.name)`", saved $($old.saved)"

    $differences = @(Compare-KeyedList @($old.files) @(Get-AuditFile $old.launchBox @($old.folders)) | ForEach-Object { $_ | Add-Member -NotePropertyName part -NotePropertyValue 'files' -PassThru })
    $now = Get-WindowsState
    foreach ($part in 'startup', 'tasks', 'programs', 'drives', 'settings') {
        if (-not (Test-HasPart $old.windows $part) -or -not (Test-HasPart $now.parts $part)) { Write-Output "NOT CHECKED: $part"; continue }
        $was = Get-PropertyOrNull $old.windows $part
        $is = Get-PropertyOrNull $now.parts $part
        $differences += @(Compare-KeyedList @($was) @($is) | ForEach-Object { $_ | Add-Member -NotePropertyName part -NotePropertyValue $part -PassThru })
    }

    $changes = @(Get-ChangeRecord $BackupRoot)
    # Older log entries cannot explain something that changed after this starting point.
    $log = @(Read-ArcadeLog $BackupRoot | Where-Object { $_.logged -ge $old.saved })
    $explained = @(); $normal = @(); $unknown = @()
    foreach ($d in $differences) {
        $line = "$($d.part): $($d.change)  $($d.key)"
        if ($d.part -ne 'files' -and $d.change -eq 'different') { $line += "  ($($d.before) -> $($d.after))" }
        $reason = Get-KnownReason $d $changes $log
        if ($reason -and $reason -notlike 'PARTLY*') { $explained += "$line  <- $reason" }
        elseif ($reason) { $unknown += "$line  <- $reason" }
        elseif ($d.part -eq 'files' -and $d.change -eq 'different' -and (Test-ChangesByItself $d.key)) { $normal += $line }
        else { $unknown += $line }
    }
    foreach ($group in @(@('Explained', $explained), @('Probably normal use, but not certain', $normal), @('NOT EXPLAINED, ask the owner', $unknown))) {
        $lines = @($group[1])
        Write-Output ''
        Write-Output "$($group[0]): $($lines.Count)"
        $lines | Select-Object -First $Show | ForEach-Object { Write-Output "  $_" }
        if ($lines.Count -gt $Show) { Write-Output "  ...and $($lines.Count - $Show) more. Use -Show to list them." }
    }
    Write-Output ''
    Write-Output 'This shows what changed, not who changed it. Nothing was changed by this check.'
    exit 0
}
catch { Write-Output "STOPPED: $($_.Exception.Message)"; exit 1 }
