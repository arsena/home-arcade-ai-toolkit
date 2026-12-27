<#
.SYNOPSIS
  Puts files back as they were before a tracked change. Only shows the plan unless -Apply is given.
.DESCRIPTION
  Nothing is thrown away: the current files are copied into the change folder first.
  If a file was changed again since, undo stops unless -Force is given.
#>
param(
    [Parameter(Mandatory = $true)][string]$ChangeFolder,
    [switch]$Apply,
    [switch]$Force
)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'ArcadeKit.psm1') -Force
try {
    $ChangeFolder = [IO.Path]::GetFullPath($ChangeFolder)
    $change = Read-ArcadeChange $ChangeFolder
    Write-Output "Change: $($change.reason) (started $($change.started))"

    $plan = @(); $conflicts = 0
    foreach ($file in @($change.files)) {
        Assert-ChangeAllowed $file.path
        $now = Get-HashOrNull $file.path
        $saved = $null
        if ($file.existed) {
            $saved = Join-Path (Join-Path $ChangeFolder 'before') $file.saved
            if ((Get-HashOrNull $saved) -ne $file.before) { throw "The saved copy of $($file.path) is missing or damaged. Nothing was changed." }
        }
        if ($now -eq $file.before) { Write-Output "already as before  $($file.path)"; continue }
        if ($change.completed -and $now -ne $file.after) {
            $conflicts++
            Write-Output "CHANGED AGAIN SINCE  $($file.path)"
        }
        if ($file.existed) { Write-Output "will put back  $($file.path)" }
        else { Write-Output "will take away (a copy is kept)  $($file.path)" }
        $plan += [pscustomobject]@{ Path = $file.path; Saved = $saved; Now = $now; Before = $file.before }
    }
    if ($plan.Count -eq 0) { Write-Output 'There is nothing to undo.'; exit 0 }
    if ($conflicts -gt 0 -and -not $Force) {
        Write-Output 'STOPPED: something changed these files after this change was finished, and undoing would lose that. Ask the owner. Use -Force only if they agree.'
        exit 3
    }
    if (-not $Apply) { Write-Output 'This is only the plan. Nothing was changed. Add -Apply to do it.'; exit 0 }

    Assert-AppsClosed @($change.mustBeClosed)

    # Copy everything first, so a failure here leaves the machine untouched.
    $keep = New-UniqueFolder $ChangeFolder ('before-undo-' + (Get-Date -Format 'yyyy-MM-dd_HHmmss'))
    $n = 0
    foreach ($step in $plan) {
        $n++
        if ($step.Now) { [void](Copy-Verified $step.Path (Join-Path $keep ('{0:D3}_{1}' -f $n, [IO.Path]::GetFileName($step.Path)))) }
    }
    foreach ($step in $plan) {
        if ($step.Saved) { [void](Copy-Verified $step.Saved $step.Path) }
        elseif ($step.Now) { Remove-Item -LiteralPath $step.Path -Force }
        if ((Get-HashOrNull $step.Path) -ne $step.Before) { throw "$($step.Path) did not go back correctly. The files from before this undo are in $keep" }
    }
    Add-ChangeToLog $ChangeFolder 'undo' "Undid: $($change.reason)" @($plan | ForEach-Object { $_.Path })
    Write-Output "Undone and checked. The files from before this undo are in $keep"
    exit 0
}
catch { Write-Output "STOPPED: $($_.Exception.Message)"; exit 1 }
