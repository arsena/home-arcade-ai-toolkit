<#
.SYNOPSIS
  READ ONLY. Reports on Windows, drives, screens, crashes, LaunchBox data and backups.
.DESCRIPTION
  Leaves out the computer name, user name, serial numbers and network details, so the
  report is safer to share. Read it before posting it anywhere all the same.
#>
param(
    [string]$LaunchBox,
    [string]$BackupRoot = $env:ARCADE_BACKUP_ROOT,
    [int]$Days = 90
)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'ArcadeKit.psm1') -Force

function Hide-User([string]$Text) {
    if ($env:USERPROFILE) { return $Text -replace [regex]::Escape($env:USERPROFILE), '%USERPROFILE%' }
    return $Text
}
function Write-Section([string]$Title, [scriptblock]$Body) {
    Write-Output ''
    Write-Output "== $Title"
    # One failed check must not hide the others, and must not look like good news.
    try { & $Body | ForEach-Object { Hide-User ([string]$_) } }
    catch { Write-Output "NOT CHECKED: $(Hide-User $_.Exception.Message)" }
}
function Get-SystemEvent([hashtable]$Filter) {
    try { return @(Get-WinEvent -FilterHashtable $Filter -ErrorAction Stop) }
    catch {
        if ($_.FullyQualifiedErrorId -like 'NoMatchingEventsFound*') { return @() }
        throw
    }
}
$since = (Get-Date).AddDays(-$Days)

Write-Output "Arcade report, $(Get-Date -Format 'yyyy-MM-dd HH:mm'). Read only: nothing was changed."

Write-Section 'What the agent may do' {
    if (-not $BackupRoot) { 'Look only. No backup folder was given, so no setup could be read.' }
    else {
        $mode = Get-ArcadeMode $BackupRoot
        "$($mode.name) $($mode.note)"
        $mode.folders | ForEach-Object { "Allowed folder: $_" }
        if ($mode.until) { "Until $($mode.until)" }
    }
}

Write-Section 'Windows and hardware' {
    $os = Get-CimInstance Win32_OperatingSystem
    "$($os.Caption), build $($os.BuildNumber), started $($os.LastBootUpTime.ToString('yyyy-MM-dd HH:mm'))"
    "Processor: $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name)"
    "Memory: $([Math]::Round($os.TotalVisibleMemorySize / 1MB)) GB"
    $board = Get-CimInstance Win32_BaseBoard
    "Motherboard: $($board.Manufacturer) $($board.Product)"
    Get-CimInstance Win32_VideoController | ForEach-Object { "Graphics: $($_.Name), driver $($_.DriverVersion)" }
}

Write-Section 'Room for upgrades' {
    $modules = @(Get-CimInstance Win32_PhysicalMemory)
    $board = @(Get-CimInstance Win32_PhysicalMemoryArray)
    $slots = ($board | Measure-Object -Property MemoryDevices -Sum).Sum
    "Memory slots: $slots, in use: $($modules.Count). The PC reports this, so check the board's manual too."
    $modules | ForEach-Object { "  $([Math]::Round($_.Capacity / 1GB)) GB at $($_.Speed), part $(([string]$_.PartNumber).Trim())" }
    $used = @([IO.DriveInfo]::GetDrives() | ForEach-Object { $_.Name.Substring(0, 1) })
    "Drive letters not in use now: $((@('DEFGHIJKLMNOPQRSTUVWXYZ'.ToCharArray() | Where-Object { $used -notcontains [string]$_ })) -join ' ')"
    'NOT CHECKED: power supply, space, free cables and ports, cooling. Look at the machine for these.'
}

Write-Section 'Devices with a problem' {
    $bad = @(Get-CimInstance Win32_PnPEntity -Filter 'ConfigManagerErrorCode <> 0')
    if ($bad.Count -eq 0) { 'None reported by Windows.' }
    $bad | ForEach-Object {
        $name = if ($_.Name) { $_.Name } else { "Unnamed device ($($_.DeviceID))" }
        $hint = if ($_.ConfigManagerErrorCode -eq 28) { ' (no driver installed)' } else { '' }
        "${name}: Windows error code $($_.ConfigManagerErrorCode)$hint"
    }
}

Write-Section 'Drives' {
    Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | ForEach-Object {
        $disk = Get-DiskNumberForPath ($_.DeviceID + '\')
        $note = ''
        if ($_.Size -and ($_.FreeSpace / $_.Size) -lt 0.05) { $note = '  LOW SPACE (may be normal for a full game drive)' }
        "$($_.DeviceID) $($_.VolumeName)  $([Math]::Round($_.FreeSpace / 1GB, 1)) GB free of $([Math]::Round($_.Size / 1GB))  physical disk $disk$note"
    }
    Get-PhysicalDisk | ForEach-Object { "Disk $($_.DeviceId): $($_.FriendlyName), $($_.MediaType), Windows says $($_.HealthStatus)" }
}

Write-Section 'Screens' {
    Add-Type -AssemblyName System.Windows.Forms
    [Windows.Forms.Screen]::AllScreens | ForEach-Object {
        "$($_.DeviceName) $($_.Bounds.Width)x$($_.Bounds.Height) at $($_.Bounds.X),$($_.Bounds.Y) main screen: $($_.Primary)"
    }
    'Display numbers can change between starts. Do not use them to identify a screen.'
}

Write-Section "Crashes and unclean shutdowns, last $Days days" {
    $unclean = @(Get-SystemEvent @{ LogName = 'System'; ProviderName = 'Microsoft-Windows-Kernel-Power'; Id = 41; StartTime = $since })
    $blue = @(Get-SystemEvent @{ LogName = 'System'; ProviderName = 'Microsoft-Windows-WER-SystemErrorReporting'; Id = 1001; StartTime = $since })
    "Unclean shutdowns: $($unclean.Count). Blue screens recorded: $($blue.Count)."
    $unclean | Select-Object -First 10 | ForEach-Object { "  $($_.TimeCreated.ToString('yyyy-MM-dd HH:mm')) unclean shutdown" }
    $blue | Select-Object -First 10 | ForEach-Object { "  $($_.TimeCreated.ToString('yyyy-MM-dd HH:mm')) blue screen" }
    $dumps = Join-Path $env:SystemRoot 'Minidump'
    if (Test-Path -LiteralPath $dumps) { "Crash records saved: $(@(Get-ChildItem -LiteralPath $dumps -Filter '*.dmp').Count)" }
}

Write-Section "Drive errors in the Windows log, last $Days days" {
    $errors = @(Get-SystemEvent @{ LogName = 'System'; ProviderName = 'disk'; Level = 1, 2, 3; StartTime = $since })
    if ($errors.Count -eq 0) { 'None logged by the disk driver.' }
    else {
        $errors | Group-Object Id | ForEach-Object { "Event $($_.Name): $($_.Count) times, latest $($_.Group[0].TimeCreated.ToString('yyyy-MM-dd HH:mm'))" }
        'Errors can come from a cable, port or power as well as from the drive.'
    }
}

Write-Section 'LaunchBox data' {
    $folder = Resolve-LaunchBox $LaunchBox
    "Folder: $folder"
    $files = @(Get-ChildItem -LiteralPath (Join-Path $folder 'Data') -Recurse -File -Filter '*.xml')
    $bad = @($files | Where-Object { Get-FileProblem $_.FullName })
    "$($files.Count) files checked, $($bad.Count) damaged"
    $bad | ForEach-Object { "DAMAGED: $($_.FullName) $(Get-FileProblem $_.FullName)" }
    $own = Join-Path $folder 'Backups'
    if (Test-Path -LiteralPath $own) {
        $newest = Get-ChildItem -LiteralPath $own -File | Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if ($newest) { "LaunchBox's own newest backup: $($newest.LastWriteTime.ToString('yyyy-MM-dd HH:mm'))" }
    }
}

Write-Section 'Toolkit backups' {
    if (-not $BackupRoot) { 'No backup folder was given.' }
    else {
        $newest = @(Get-VerifiedBackup (Join-Path $BackupRoot 'LaunchBox-Data') 'LaunchBox-Data')
        if ($newest.Count -eq 0) { "NO BACKUP of LaunchBox data in $BackupRoot" }
        else { "$($newest.Count) backup(s) of LaunchBox data, newest $($newest[0].Name)" }
    }
}
exit 0
