# Shared functions for the Home Arcade Toolkit.
# Works in Windows PowerShell 5.1 (built into Windows 10 and 11) and PowerShell 7.
# Nothing in this module changes a file unless a calling script asks it to.

Set-StrictMode -Version 2.0

$script:ManifestName = 'arcade-change.json'
$script:BackupMarkerName = 'arcade-backup.json'

function Split-PathList {
    # "powershell -File" passes a list as one string, so lists are separated by |,
    # a character that Windows never allows in a file name.
    param([string[]]$Value)
    foreach ($item in @($Value)) {
        if ([string]::IsNullOrEmpty($item)) { continue }
        foreach ($part in $item.Split('|')) {
            if ($part.Trim()) { $part.Trim() }
        }
    }
}

function Test-IsInside {
    param([string]$Path, [string]$Folder)
    $separators = [char[]]@([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
    $p = [IO.Path]::GetFullPath($Path).TrimEnd($separators)
    $f = [IO.Path]::GetFullPath($Folder).TrimEnd($separators)
    if ($p -eq $f) { return $true }
    return $p.StartsWith($f + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)
}

function Assert-FullPath {
    param([string]$Path)
    if (-not [IO.Path]::IsPathRooted($Path)) {
        throw "Use a full path, including the drive letter: $Path"
    }
}

function Assert-NoLink {
    # A link could send a write somewhere the owner did not approve.
    param([string]$Path)
    $current = [IO.Path]::GetFullPath($Path)
    while ($current) {
        if (Test-Path -LiteralPath $current) {
            $item = Get-Item -LiteralPath $current -Force
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
                throw "Refused: $current is a link to another place. Use the real path instead."
            }
        }
        $current = [IO.Path]::GetDirectoryName($current)
    }
}

function Assert-ChangeAllowed {
    # Only single files outside Windows itself can be part of a tracked change.
    param([string]$Path)
    Assert-FullPath $Path
    Assert-NoLink $Path
    if (Test-Path -LiteralPath $Path -PathType Container) {
        throw "Refused: $Path is a folder. List the exact files that will change."
    }
    $blocked = @($env:SystemRoot)
    if ($env:SystemDrive) {
        foreach ($name in 'Boot', 'EFI', 'Recovery', 'System Volume Information') {
            $blocked += ($env:SystemDrive + '\' + $name)
        }
    }
    foreach ($folder in $blocked) {
        if ($folder -and (Test-IsInside $Path $folder)) {
            throw "Refused: $Path belongs to Windows. This toolkit does not change Windows files."
        }
    }
}

function Resolve-BackupRoot {
    param([string]$BackupRoot, [string]$LaunchBox)
    if (-not $BackupRoot) {
        throw 'No backup folder was given. Use -BackupRoot, for example -BackupRoot "P:\Arcade-Backups". A drive the owner added is the best place.'
    }
    Assert-FullPath $BackupRoot
    $full = [IO.Path]::GetFullPath($BackupRoot)
    if ([IO.Path]::GetPathRoot($full) -eq $full) {
        throw "Use a folder for backups, not the top of a drive: $full"
    }
    Assert-NoLink $full
    if ($LaunchBox -and (Test-IsInside $full $LaunchBox)) {
        throw 'Refused: the backup folder is inside LaunchBox. A backup there would be lost along with LaunchBox.'
    }
    if ($env:SystemRoot -and (Test-IsInside $full $env:SystemRoot)) {
        throw 'Refused: the backup folder is inside Windows.'
    }
    return $full
}

function Get-DiskNumberForPath {
    # Returns $null when Windows cannot say, for example for a network folder.
    param([string]$Path)
    try {
        $letter = [IO.Path]::GetPathRoot([IO.Path]::GetFullPath($Path)).Substring(0, 1)
        return (Get-Partition -DriveLetter $letter -ErrorAction Stop).DiskNumber
    }
    catch { return $null }
}

function Get-SameDiskWarning {
    param([string]$Source, [string]$Destination)
    $a = Get-DiskNumberForPath $Source
    $b = Get-DiskNumberForPath $Destination
    if ($null -eq $a -or $null -eq $b) {
        return 'Could not tell whether the backup is on a different physical disk. Check this with the owner.'
    }
    if ($a -eq $b) {
        return 'The backup is on the SAME physical disk as the original. It protects against mistakes, but not against that disk failing.'
    }
    return $null
}

function Get-FileProblem {
    # Returns a short description of damage, or $null when the file looks fine.
    param([string]$Path)
    try {
        $stream = New-Object IO.FileStream($Path, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
        try {
            $memory = New-Object IO.MemoryStream
            $stream.CopyTo($memory)
            $bytes = $memory.ToArray()
        }
        finally { $stream.Dispose() }
    }
    catch { return "could not be read: $($_.Exception.Message)" }

    if ($bytes.Length -eq 0) { return 'empty (0 bytes)' }

    if ([IO.Path]::GetExtension($Path) -ne '.xml') { return $null }

    $isUtf16 = $bytes.Length -ge 2 -and (
        ($bytes[0] -eq 0xFF -and $bytes[1] -eq 0xFE) -or ($bytes[0] -eq 0xFE -and $bytes[1] -eq 0xFF))
    if (-not $isUtf16) {
        $zeroAt = [Array]::IndexOf($bytes, [byte]0)
        if ($zeroAt -eq 0) { return 'blanked (filled with zero bytes)' }
        if ($zeroAt -gt 0) { return "damaged (zero bytes from position $zeroAt)" }
    }

    $settings = New-Object Xml.XmlReaderSettings
    $settings.DtdProcessing = [Xml.DtdProcessing]::Ignore
    $settings.XmlResolver = $null
    $settings.CheckCharacters = $false
    $reader = $null
    try {
        $reader = [Xml.XmlReader]::Create((New-Object IO.MemoryStream(, $bytes)), $settings)
        while ($reader.Read()) { }
    }
    catch {
        $problem = $_.Exception
        if ($problem.InnerException) { $problem = $problem.InnerException }
        return "not valid XML: $($problem.Message)"
    }
    finally { if ($reader) { $reader.Dispose() } }
    return $null
}

function Resolve-LaunchBox {
    # Finds LaunchBox folders. Never guesses when there is more than one.
    param([string]$LaunchBox)
    if ($LaunchBox) {
        Assert-FullPath $LaunchBox
        if (-not (Test-Path -LiteralPath (Join-Path $LaunchBox 'Data') -PathType Container)) {
            throw "This does not look like a LaunchBox folder, because it has no Data folder: $LaunchBox"
        }
        return [IO.Path]::GetFullPath($LaunchBox)
    }
    $candidates = @()
    if ($env:USERPROFILE) { $candidates += (Join-Path $env:USERPROFILE 'LaunchBox') }
    foreach ($drive in [IO.DriveInfo]::GetDrives()) {
        if ($drive.DriveType -eq [IO.DriveType]::Fixed -and $drive.IsReady) {
            $candidates += (Join-Path $drive.RootDirectory.FullName 'LaunchBox')
        }
    }
    $found = @($candidates | Select-Object -Unique | Where-Object {
            Test-Path -LiteralPath (Join-Path $_ 'Data') -PathType Container })
    if ($found.Count -eq 1) { return $found[0] }
    if ($found.Count -eq 0) { throw 'LaunchBox was not found. Give its folder with -LaunchBox.' }
    throw "More than one LaunchBox was found. Ask the owner which one is used, then pass it with -LaunchBox: $($found -join '; ')"
}

function Get-RunningApp {
    param([string[]]$Name)
    foreach ($n in @($Name)) {
        if (-not $n) { continue }
        $clean = $n -replace '\.exe$', ''
        if (Get-Process -Name $clean -ErrorAction SilentlyContinue) { $clean }
    }
}

function Assert-AppsClosed {
    # The toolkit never closes a program itself. Someone may be playing.
    param([string[]]$Name)
    $running = @(Get-RunningApp $Name)
    if ($running.Count -gt 0) {
        throw "Refused: $($running -join ', ') is running and could overwrite this work. Ask the owner to exit it, wait 30 seconds, then try again."
    }
}

function Get-Sha256 {
    # Uses .NET directly. Get-FileHash can go missing when PowerShell 5.1 is started from PowerShell 7.
    param([string]$Path)
    $sha = [Security.Cryptography.SHA256]::Create()
    $stream = New-Object IO.FileStream($Path, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
    try { return [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-', '') }
    finally { $stream.Dispose(); $sha.Dispose() }
}

function Copy-Verified {
    # Copies through a temporary file, then checks the copy before it takes the real name.
    param([string]$Source, [string]$Destination)
    $folder = [IO.Path]::GetDirectoryName($Destination)
    if (-not (Test-Path -LiteralPath $folder)) {
        New-Item -ItemType Directory -Path $folder -Force | Out-Null
    }
    $temporary = $Destination + '.arcadekit-tmp'
    try {
        Copy-Item -LiteralPath $Source -Destination $temporary -Force -ErrorAction Stop
        $want = Get-Sha256 $Source
        $got = Get-Sha256 $temporary
        if ($want -ne $got) { throw "The copy of $Source did not match the original." }
        Move-Item -LiteralPath $temporary -Destination $Destination -Force -ErrorAction Stop
    }
    finally {
        if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary -Force }
    }
    return $want
}

function Get-HashOrNull {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $null }
    return Get-Sha256 $Path
}

function Write-Json {
    param($Value, [string]$Path)
    $text = $Value | ConvertTo-Json -Depth 6
    [IO.File]::WriteAllText($Path, $text, (New-Object Text.UTF8Encoding($false)))
}

function Read-Json {
    param([string]$Path)
    return [IO.File]::ReadAllText($Path) | ConvertFrom-Json
}

function Get-FreeByte {
    param([string]$Path)
    try { return (New-Object IO.DriveInfo([IO.Path]::GetPathRoot([IO.Path]::GetFullPath($Path)))).AvailableFreeSpace }
    catch { return $null }
}

function New-UniqueFolder {
    param([string]$Parent, [string]$Name)
    $path = Join-Path $Parent $Name
    $n = 2
    while (Test-Path -LiteralPath $path) {
        $path = Join-Path $Parent "$Name-$n"
        $n++
    }
    New-Item -ItemType Directory -Path $path -Force -ErrorAction Stop | Out-Null
    return $path
}

function New-VerifiedBackup {
    # Copies a list of files into a new dated folder and checks every copy.
    # Items need FullName, Length and Relative.
    param([object[]]$Item, [string]$Parent, [string]$Kind, [int]$Keep)
    if (@($Item).Count -eq 0) { throw 'There is nothing to back up.' }

    $size = ($Item | Measure-Object -Property Length -Sum).Sum
    $free = Get-FreeByte $Parent
    if ($null -ne $free -and $free -lt ($size + 1GB)) {
        throw ("Not enough room for the backup. It needs {0:N1} GB plus 1 GB spare, and {1:N1} GB is free." -f ($size / 1GB), ($free / 1GB))
    }

    $previous = @(Get-VerifiedBackup $Parent $Kind)
    $work = New-UniqueFolder $Parent ('unfinished-' + (Get-Date -Format 'yyyy-MM-dd_HHmmss'))
    $files = New-Object Collections.ArrayList
    foreach ($entry in $Item) {
        $hash = Copy-Verified $entry.FullName (Join-Path (Join-Path $work 'files') $entry.Relative)
        [void]$files.Add([pscustomobject]@{ path = $entry.Relative; sha256 = $hash })
    }
    Write-Json ([pscustomobject]@{
            kind = $Kind; created = (Get-Date).ToString('o'); bytes = $size; count = $files.Count; files = $files.ToArray()
        }) (Join-Path $work $script:BackupMarkerName)

    $name = Get-Date -Format 'yyyy-MM-dd_HHmmss'
    $final = Join-Path $Parent $name
    $n = 2
    while (Test-Path -LiteralPath $final) { $final = Join-Path $Parent "$name-$n"; $n++ }
    Move-Item -LiteralPath $work -Destination $final -ErrorAction Stop

    # A sudden shrink can mean lost data, so old backups are kept until someone looks.
    $shrunk = $previous.Count -gt 0 -and $size -lt ($previous[0].Bytes / 2)
    $removed = 0
    if (-not $shrunk) {
        foreach ($old in @($previous | Select-Object -Skip ([Math]::Max($Keep, 3) - 1))) {
            Remove-Item -LiteralPath $old.Folder -Recurse -Force
            $removed++
        }
    }
    return [pscustomobject]@{ Folder = $final; Count = $files.Count; Bytes = $size; Shrunk = $shrunk; Removed = $removed }
}

function Get-VerifiedBackup {
    # Finished backups of one kind, newest first. Folders without our marker are ignored.
    param([string]$Parent, [string]$Kind)
    if (-not (Test-Path -LiteralPath $Parent)) { return }
    $found = foreach ($folder in Get-ChildItem -LiteralPath $Parent -Directory) {
        if ($folder.Name -notmatch '^\d{4}-\d{2}-\d{2}_\d{6}(-\d+)?$') { continue }
        $marker = Join-Path $folder.FullName $script:BackupMarkerName
        if (-not (Test-Path -LiteralPath $marker)) { continue }
        try { $info = Read-Json $marker } catch { continue }
        if ($info.kind -ne $Kind) { continue }
        [pscustomobject]@{ Folder = $folder.FullName; Name = $folder.Name; Bytes = $info.bytes; Count = $info.count }
    }
    $found | Sort-Object Name -Descending
}

function New-ArcadeChange {
    param(
        [string]$BackupRoot, [string]$Reason, [string[]]$Path, [string[]]$NewPath, [string[]]$MustBeClosed
    )
    $existing = @(Split-PathList $Path)
    $created = @(Split-PathList $NewPath)
    if (($existing.Count + $created.Count) -eq 0) { throw 'List at least one file with -Path or -NewPath.' }
    foreach ($p in ($existing + $created)) {
        Assert-ChangeAllowed $p
        if (Test-IsInside $p $BackupRoot) { throw "Refused: $p is one of the backups." }
    }
    foreach ($p in $existing) {
        if (-not (Test-Path -LiteralPath $p -PathType Leaf)) {
            throw "File not found: $p. Use -NewPath for a file that does not exist yet."
        }
    }
    foreach ($p in $created) {
        if (Test-Path -LiteralPath $p) { throw "$p already exists. Use -Path so it gets backed up." }
    }
    $apps = @(@('BigBox', 'LaunchBox') + @(Split-PathList $MustBeClosed) | Select-Object -Unique)
    Assert-AppsClosed $apps

    $slug = ($Reason.ToLowerInvariant() -replace '[^a-z0-9]+', '-').Trim('-')
    if (-not $slug) { $slug = 'change' }
    if ($slug.Length -gt 40) { $slug = $slug.Substring(0, 40).Trim('-') }
    $changes = Join-Path $BackupRoot 'Changes'
    $folder = New-UniqueFolder $changes ((Get-Date -Format 'yyyy-MM-dd_HHmmss') + '_' + $slug)

    $entries = New-Object Collections.ArrayList
    $index = 0
    foreach ($p in $existing) {
        $index++
        $saved = '{0:D3}_{1}' -f $index, [IO.Path]::GetFileName($p)
        $hash = Copy-Verified $p (Join-Path (Join-Path $folder 'before') $saved)
        [void]$entries.Add([pscustomobject]@{
                path = [IO.Path]::GetFullPath($p); existed = $true; saved = $saved; before = $hash; after = $null })
    }
    foreach ($p in $created) {
        [void]$entries.Add([pscustomobject]@{
                path = [IO.Path]::GetFullPath($p); existed = $false; saved = $null; before = $null; after = $null })
    }
    Write-Json ([pscustomobject]@{
            version = 1; reason = $Reason; started = (Get-Date).ToString('o'); completed = $null
            mustBeClosed = $apps; files = $entries.ToArray()
        }) (Join-Path $folder $script:ManifestName)

    # The undo tool travels with the backup, so it works even if the toolkit is moved.
    $tool = Join-Path $folder 'tool'
    New-Item -ItemType Directory -Path $tool -Force | Out-Null
    foreach ($name in 'ArcadeKit.psm1', 'Undo-ArcadeChange.ps1') {
        [void](Copy-Verified (Join-Path $PSScriptRoot $name) (Join-Path $tool $name))
    }
    $cmd = @(
        '@echo off'
        'setlocal'
        'rem Lets Windows PowerShell find its own parts, whatever started this file.'
        'set "PSModulePath="'
        'rem Shows what would be put back, then asks before doing it.'
        'set "PS=powershell -NoProfile -ExecutionPolicy Bypass -File"'
        '%PS% "%~dp0tool\Undo-ArcadeChange.ps1" -ChangeFolder "%~dp0."'
        'if errorlevel 1 goto end'
        'echo.'
        'set "ANSWER="'
        'set /p "ANSWER=Type YES to undo this change: "'
        'if /i not "%ANSWER%"=="YES" echo Nothing was changed.& goto end'
        '%PS% "%~dp0tool\Undo-ArcadeChange.ps1" -ChangeFolder "%~dp0." -Apply'
        ':end'
        'pause'
    ) -join "`r`n"
    [IO.File]::WriteAllText((Join-Path $folder 'UNDO.cmd'), $cmd + "`r`n", [Text.Encoding]::ASCII)
    return $folder
}

function Read-ArcadeChange {
    param([string]$ChangeFolder)
    $path = Join-Path $ChangeFolder $script:ManifestName
    if (-not (Test-Path -LiteralPath $path)) { throw "This is not a change folder: $ChangeFolder" }
    return Read-Json $path
}

function Complete-ArcadeChangeRecord {
    param([string]$ChangeFolder)
    $change = Read-ArcadeChange $ChangeFolder
    if ($change.completed) { throw 'This change is already finished. Start a new one for more edits.' }
    $result = foreach ($file in @($change.files)) {
        $file.after = Get-HashOrNull $file.path
        $state = 'changed'
        if (-not $file.after) { $state = if ($file.existed) { 'MISSING' } else { 'not created' } }
        elseif ($file.after -eq $file.before) { $state = 'unchanged' }
        elseif (-not $file.existed) { $state = 'created' }
        $problem = if ($file.after) { Get-FileProblem $file.path } else { $null }
        [pscustomobject]@{ Path = $file.path; State = $state; Problem = $problem }
    }
    $change.completed = (Get-Date).ToString('o')
    Write-Json $change (Join-Path $ChangeFolder $script:ManifestName)
    return $result
}

function Compare-ArcadeDevice {
    # Says what was unplugged, added or moved to another port between two device lists.
    param([object[]]$Before, [object[]]$Now)
    $gone = @($Before | Where-Object { $_ -and @($Now | ForEach-Object { $_.id }) -notcontains $_.id })
    $added = @($Now | Where-Object { $_ -and @($Before | ForEach-Object { $_.id }) -notcontains $_.id })
    foreach ($old in $gone) {
        # The middle part of an ID is the model. The last part changes with the port.
        $model = ($old.id -split '\\')[1]
        $match = $added | Where-Object { ($_.id -split '\\')[1] -eq $model } | Select-Object -First 1
        if ($match) {
            $added = @($added | Where-Object { $_.id -ne $match.id })
            "same model, new ID (probably moved to another port): $($old.name) $($old.id) -> $($match.id)"
        }
        else { "no longer connected: $($old.name) $($old.id)" }
    }
    foreach ($new in $added) { "newly connected: $($new.name) $($new.id)" }
}

Export-ModuleMember -Function *
