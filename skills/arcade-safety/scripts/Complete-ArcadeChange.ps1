<#
.SYNOPSIS
  Run this right AFTER editing. Checks the edited files and records them, so undo can tell if something else changed them later.
#>
param([Parameter(Mandatory = $true)][string]$ChangeFolder)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'ArcadeKit.psm1') -Force
try {
    $bad = 0
    foreach ($file in @(Complete-ArcadeChangeRecord $ChangeFolder)) {
        $line = "$($file.State)  $($file.Path)"
        if ($file.Problem) { $line += "  PROBLEM: $($file.Problem)" }
        if ($file.Problem -or $file.State -eq 'MISSING') { $bad++ }
        Write-Output $line
    }
    if ($bad -gt 0) {
        Write-Output "$bad file(s) have a problem. Undo this change now, before opening Big Box: $ChangeFolder"
        exit 2
    }
    Write-Output "Change recorded. Undo: $(Join-Path $ChangeFolder 'UNDO.cmd')"
    exit 0
}
catch { Write-Output "STOPPED: $($_.Exception.Message)"; exit 1 }
