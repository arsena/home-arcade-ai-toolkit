<#
.SYNOPSIS
  Lists controllers, light guns, mice and keyboard-style button boards, and shows what changed since a saved list.
.DESCRIPTION
  READ ONLY for the arcade. With -Save it writes one list to the backup folder.
  Device IDs can include serial numbers, so don't post the list in public.
.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File Get-ArcadeDevice.ps1 -BackupRoot "P:\Arcade-Backups" -Save
#>
param(
    [string]$BackupRoot = $env:ARCADE_BACKUP_ROOT,
    [switch]$Save
)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'ArcadeKit.psm1') -Force
try {
    # The usage codes work in every Windows language. A light gun usually reports as a mouse.
    $usage = @{ 'HID_DEVICE_UP:0001_U:0004' = 'joystick'; 'HID_DEVICE_UP:0001_U:0005' = 'gamepad'
        'HID_DEVICE_UP:0001_U:0002' = 'mouse or gun'; 'HID_DEVICE_UP:0001_U:0006' = 'keyboard or button board' }
    $devices = @(foreach ($d in Get-CimInstance Win32_PnPEntity -Filter "PNPDeviceID LIKE 'HID%'") {
            $kind = $null
            foreach ($id in @($d.HardwareID) + @($d.CompatibleID)) {
                if ($id -and $usage.ContainsKey($id)) { $kind = $usage[$id]; break }
            }
            if ($kind) { [pscustomobject]@{ kind = $kind; name = $d.Name; id = $d.PNPDeviceID } }
        })
    Write-Output "$($devices.Count) connected input device(s):"
    $devices | Sort-Object kind, id | ForEach-Object { Write-Output "  $($_.kind): $($_.name)  $($_.id)" }
    Write-Output 'Windows does not say which one is player 1. Find that out by pressing buttons.'

    if ($BackupRoot) {
        $BackupRoot = Resolve-BackupRoot $BackupRoot
        $folder = Join-Path $BackupRoot 'Devices'
        $last = $null
        if (Test-Path -LiteralPath $folder) {
            $last = Get-ChildItem -LiteralPath $folder -File -Filter 'devices_*.json' | Sort-Object Name -Descending | Select-Object -First 1
        }
        if ($last) {
            Write-Output "Compared with $($last.Name):"
            $lines = @(Compare-ArcadeDevice @((Read-Json $last.FullName).devices) $devices)
            if ($lines.Count -eq 0) { Write-Output '  no difference' } else { $lines | ForEach-Object { Write-Output "  $_" } }
        }
        else { Write-Output 'There is no saved list to compare with.' }
        if ($Save) {
            New-Item -ItemType Directory -Path $folder -Force | Out-Null
            $file = Join-Path $folder ('devices_' + (Get-Date -Format 'yyyy-MM-dd_HHmmss') + '.json')
            Write-Json ([pscustomobject]@{ created = (Get-Date).ToString('o'); devices = $devices }) $file
            Write-Output "Saved: $file"
        }
    }
    elseif ($Save) { throw 'Give a folder with -BackupRoot to save the list.' }
    exit 0
}
catch { Write-Output "STOPPED: $($_.Exception.Message)"; exit 1 }
