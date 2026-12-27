<#
.SYNOPSIS
  READ ONLY. Checks every XML file in LaunchBox's Data folder for blank or damaged files.
.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File Test-LaunchBoxData.ps1 -LaunchBox "C:\LaunchBox"
#>
param(
    [string]$LaunchBox,
    # Check another folder of LaunchBox data instead, such as an extracted backup.
    [string]$DataFolder
)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'ArcadeKit.psm1') -Force
try {
    if (-not $DataFolder) { $DataFolder = Join-Path (Resolve-LaunchBox $LaunchBox) 'Data' }
    $files = @(Get-ChildItem -LiteralPath $DataFolder -Recurse -File -Filter '*.xml')
    if ($files.Count -eq 0) { throw "No XML files were found in $DataFolder" }
    $bad = 0
    foreach ($file in $files) {
        $problem = Get-FileProblem $file.FullName
        if ($problem) {
            $bad++
            Write-Output "DAMAGED  $($file.FullName)  $problem"
        }
    }
    Write-Output "$($files.Count) files checked, $bad damaged. Nothing was changed."
    if (-not (Test-Path -LiteralPath (Join-Path $DataFolder 'Settings.xml'))) {
        Write-Output 'WARNING  Settings.xml is missing from this folder.'
        exit 2
    }
    if ($bad -gt 0) { exit 2 }
    exit 0
}
catch { Write-Output "STOPPED: $($_.Exception.Message)"; exit 1 }
