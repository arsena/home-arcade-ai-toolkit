# Shared functions for the Home Arcade AI Toolkit.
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
    Assert-ModeAllows $BackupRoot ($existing + $created)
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
    Add-ChangeToLog $folder 'change started' $Reason @($entries | ForEach-Object { $_.path })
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
    Add-ChangeToLog $ChangeFolder 'change' $change.reason @($result | ForEach-Object { "$($_.Path) ($($_.State))" })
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

# --- Audit log -------------------------------------------------------------

function Get-PropertyOrNull {
    param($Object, [string]$Name)
    if ($null -eq $Object) { return $null }
    $property = $Object.PSObject.Properties[$Name]
    if ($property) { return $property.Value }
    return $null
}

function Get-AuditFolder {
    param([string]$BackupRoot)
    return (Join-Path $BackupRoot 'Audit')
}

function Read-ArcadeLog {
    param([string]$BackupRoot)
    $file = Join-Path (Get-AuditFolder $BackupRoot) 'audit-log.jsonl'
    if (-not (Test-Path -LiteralPath $file)) { return }
    $number = 0
    foreach ($line in [IO.File]::ReadAllLines($file)) {
        $number++
        if (-not $line.Trim()) { continue }
        try { $line | ConvertFrom-Json }
        catch {
            [pscustomobject]@{ logged = '(unreadable)'; happened = $null; kind = 'damaged line'; what = "Line $number of the log could not be read"
                where = @(); before = $null; after = $null; undo = $null; basis = $null }
        }
    }
}

function Format-ArcadeLogEntry {
    param($Entry)
    $date = $Entry.logged
    if ($Entry.happened) { $date = "$($Entry.happened) (logged $($Entry.logged))" }
    "$date  [$($Entry.kind)] $($Entry.what)"
    foreach ($place in @($Entry.where)) { if ($place) { "    where: $place" } }
    foreach ($name in 'before', 'after', 'undo', 'basis') {
        $value = Get-PropertyOrNull $Entry $name
        if ($value) { "    ${name}: $value" }
    }
}

function Add-ArcadeLog {
    # Entries are only ever added. The text copy is remade from them each time.
    param([string]$BackupRoot, [string]$Kind, [string]$What, [string[]]$Where, [string]$Before, [string]$After,
        [string]$Undo, [string]$Basis, [string]$Happened)
    $folder = Get-AuditFolder $BackupRoot
    if (-not (Test-Path -LiteralPath $folder)) { New-Item -ItemType Directory -Path $folder -Force | Out-Null }
    $entry = [pscustomobject]@{
        logged = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); happened = $Happened; kind = $Kind; what = $What
        where = @($Where | Where-Object { $_ }); before = $Before; after = $After; undo = $Undo; basis = $Basis
    }
    $utf8 = New-Object Text.UTF8Encoding($false)
    [IO.File]::AppendAllText((Join-Path $folder 'audit-log.jsonl'), (($entry | ConvertTo-Json -Depth 4 -Compress) + "`r`n"), $utf8)
    $text = @('What was changed on this arcade, oldest first. This file is remade each time, so do not edit it.', '')
    foreach ($e in @(Read-ArcadeLog $BackupRoot)) { $text += @(Format-ArcadeLogEntry $e) }
    [IO.File]::WriteAllText((Join-Path $folder 'AUDIT-LOG.txt'), (($text -join "`r`n") + "`r`n"), $utf8)
}

function Add-ChangeToLog {
    # A log that cannot be written must not stop an undo, but it must be said.
    param([string]$ChangeFolder, [string]$Kind, [string]$What, [string[]]$Where)
    try {
        $parent = [IO.Path]::GetDirectoryName($ChangeFolder.TrimEnd('\', '/'))
        if ([IO.Path]::GetFileName($parent) -ne 'Changes') { throw 'the change folder was moved out of the backup folder' }
        $undo = $null
        if ($Kind -ne 'undo') { $undo = Join-Path $ChangeFolder 'UNDO.cmd' }
        Add-ArcadeLog -BackupRoot ([IO.Path]::GetDirectoryName($parent)) -Kind $Kind -What $What -Where $Where -Undo $undo -Basis 'recorded by the toolkit'
    }
    catch { Write-Warning "This was not added to the audit log: $($_.Exception.Message)" }
}

# --- Starting point and comparison ------------------------------------------

function Get-RegistryValueList {
    param([string]$Key)
    if (-not (Test-Path -LiteralPath $Key)) { return }
    $item = Get-Item -LiteralPath $Key
    foreach ($name in $item.GetValueNames()) {
        [pscustomobject]@{ key = "$Key\$name"; value = [string]$item.GetValue($name); date = $null }
    }
}

function Get-StartupItem {
    foreach ($key in 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run',
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run') { Get-RegistryValueList $key }
    foreach ($name in 'Startup', 'CommonStartup') {
        $folder = [Environment]::GetFolderPath($name)
        if ($folder -and (Test-Path -LiteralPath $folder)) {
            Get-ChildItem -LiteralPath $folder -File -Force | Where-Object { $_.Name -ne 'desktop.ini' } | ForEach-Object {
                [pscustomobject]@{ key = $_.FullName; value = (Get-HashOrNull $_.FullName); date = $_.CreationTime.ToString('yyyy-MM-dd HH:mm:ss') }
            }
        }
    }
}

function Get-OwnTask {
    # Leaves out the tasks that come with Windows.
    Get-ScheduledTask -ErrorAction Stop | Where-Object { $_.TaskPath -notlike '\Microsoft\*' } | ForEach-Object {
        $actions = @($_.Actions | ForEach-Object { "$(Get-PropertyOrNull $_ 'Execute') $(Get-PropertyOrNull $_ 'Arguments')".Trim() }) -join '; '
        $date = $null; $parsed = [datetime]::MinValue
        if ($_.Date -and [datetime]::TryParse([string]$_.Date, [ref]$parsed)) { $date = $parsed.ToString('yyyy-MM-dd HH:mm:ss') }
        [pscustomobject]@{ key = $_.TaskPath + $_.TaskName; value = "$actions (on: $($_.Settings.Enabled))"; date = $date }
    }
}

function Get-InstalledProgram {
    $seen = @{}
    foreach ($key in 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall',
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall') {
        if (-not (Test-Path -LiteralPath $key)) { continue }
        foreach ($sub in Get-ChildItem -LiteralPath $key) {
            $name = $sub.GetValue('DisplayName')
            if (-not $name -or $sub.GetValue('SystemComponent') -eq 1 -or $seen.ContainsKey($name)) { continue }
            $seen[$name] = $true
            $date = $null
            if ([string]$sub.GetValue('InstallDate') -match '^(\d{4})(\d{2})(\d{2})$') { $date = "$($Matches[1])-$($Matches[2])-$($Matches[3]) 00:00:00" }
            [pscustomobject]@{ key = [string]$name; value = [string]$sub.GetValue('DisplayVersion'); date = $date }
        }
    }
}

function Get-DriveList {
    # The hidden folder Windows makes on a drive shows roughly when it was formatted.
    foreach ($d in Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' -ErrorAction Stop) {
        $date = $null
        $marker = Get-Item -LiteralPath ($d.DeviceID + '\System Volume Information') -Force -ErrorAction SilentlyContinue
        if ($marker) { $date = $marker.CreationTime.ToString('yyyy-MM-dd HH:mm:ss') }
        [pscustomobject]@{ key = $d.DeviceID; value = "$($d.VolumeName), $([Math]::Round($d.Size / 1GB)) GB"; date = $date }
    }
}

function Get-BasicSetting {
    $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
    [pscustomobject]@{ key = 'Windows build'; value = [string]$os.BuildNumber; date = $null }
    Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
    $screens = @([Windows.Forms.Screen]::AllScreens | Sort-Object { $_.Bounds.X }, { $_.Bounds.Y } | ForEach-Object {
            $main = ''; if ($_.Primary) { $main = ' main' }
            "$($_.Bounds.Width)x$($_.Bounds.Height) at $($_.Bounds.X),$($_.Bounds.Y)$main" })
    [pscustomobject]@{ key = 'Screens'; value = ($screens -join '; '); date = $null }
}

$script:SettingExtensions = '.ini', '.cfg', '.xml', '.json', '.opt', '.conf', '.config', '.lay', '.ipc', '.cmd', '.bat', '.ps1', '.vbs', '.ahk'

function Get-AuditFile {
    # LaunchBox's Data folder, plus small settings files in the folders the owner names.
    param([string]$LaunchBox, [string[]]$Folder, [switch]$NoHash)
    $sources = @()
    if ($LaunchBox) { $sources += (Join-Path $LaunchBox 'Data') }
    $sources += @(Split-PathList $Folder)
    $seen = @{}
    foreach ($source in $sources) {
        Assert-FullPath $source
        # Everything in LaunchBox's Data folder counts, whatever its type.
        $everything = $LaunchBox -and $source -eq (Join-Path $LaunchBox 'Data')
        if (-not (Test-Path -LiteralPath $source -PathType Container)) { throw "Folder not found: $source" }
        if ([IO.Path]::GetPathRoot($source).TrimEnd('\', '/') -eq $source.TrimEnd('\', '/')) { throw "Give a program's own folder, not a whole drive: $source" }
        foreach ($file in Get-ChildItem -LiteralPath $source -Recurse -File -Force) {
            if ($seen.ContainsKey($file.FullName)) { continue }
            if (-not $everything -and
                ($script:SettingExtensions -notcontains $file.Extension -or $file.Length -gt 5MB)) { continue }
            $seen[$file.FullName] = $true
            $hash = $null
            if (-not $NoHash) { $hash = Get-HashOrNull $file.FullName }
            [pscustomobject]@{ key = $file.FullName; value = $hash
                created = $file.CreationTime.ToString('yyyy-MM-dd HH:mm:ss'); modified = $file.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss') }
        }
    }
}

function Get-WindowsState {
    # A part that cannot be read is listed, so it is never mistaken for "no change".
    $state = [ordered]@{}; $problems = @()
    $parts = [ordered]@{ startup = { Get-StartupItem }; tasks = { Get-OwnTask }; programs = { Get-InstalledProgram }; drives = { Get-DriveList }; settings = { Get-BasicSetting } }
    foreach ($name in $parts.Keys) {
        try {
            if (-not $env:SystemRoot) { throw 'this is not Windows' }
            $state[$name] = @(& $parts[$name])
        }
        catch { $state[$name] = $null; $problems += "${name}: $($_.Exception.Message)" }
    }
    return [pscustomobject]@{ parts = [pscustomobject]$state; notChecked = $problems }
}

function Test-HasPart {
    # An empty list was checked and found empty. Only a missing or null part was not checked.
    param($Object, [string]$Name)
    $property = $Object.PSObject.Properties[$Name]
    return ($null -ne $property -and $null -ne $property.Value)
}

function Compare-KeyedList {
    param([object[]]$Before, [object[]]$Now)
    $old = @{}; $new = @{}
    foreach ($item in @($Before)) { if ($item) { $old[$item.key] = $item } }
    foreach ($item in @($Now)) { if ($item) { $new[$item.key] = $item } }
    foreach ($key in @($new.Keys | Sort-Object)) {
        if (-not $old.ContainsKey($key)) { [pscustomobject]@{ change = 'new'; key = $key; before = $null; after = $new[$key].value } }
        elseif ($old[$key].value -ne $new[$key].value) { [pscustomobject]@{ change = 'different'; key = $key; before = $old[$key].value; after = $new[$key].value } }
    }
    foreach ($key in @($old.Keys | Sort-Object)) {
        if (-not $new.ContainsKey($key)) { [pscustomobject]@{ change = 'gone'; key = $key; before = $old[$key].value; after = $null } }
    }
}

function Get-KnownReason {
    # Explains a difference from the toolkit's own records, or returns $null.
    param($Difference, [object[]]$Change, [object[]]$Log)
    $sameFile = $null; $reverted = $null
    foreach ($record in @($Change)) {
        if (-not $record) { continue }
        foreach ($file in @($record.files)) {
            if ($file.path -ne $Difference.key) { continue }
            if ($record.completed -and $file.after -eq $Difference.after) { return "toolkit change: $($record.reason)" }
            $sameFile = $record.reason
            if ($record.completed -and $file.before -eq $Difference.after) { $reverted = $record.reason }
        }
    }
    foreach ($entry in @($Log)) {
        if (-not $entry -or $entry.kind -in 'change', 'change started') { continue }
        if ($entry.kind -eq 'undo' -and -not $reverted) { continue }
        if (@($entry.where) -contains $Difference.key) { return "logged: $($entry.what)" }
    }
    if ($reverted) { return "PARTLY KNOWN: back to how it was before a toolkit change ($reverted)" }
    if ($sameFile) { return "PARTLY KNOWN: changed by the toolkit ($sameFile), and by something else too" }
    return $null
}

function Test-ChangesByItself {
    # Files that LaunchBox and the emulators rewrite in normal use.
    param([string]$Path)
    $name = [IO.Path]::GetFileName($Path)
    return ($Path -match '[\\/]Data[\\/]Platforms[\\/]' -or $name -in 'ListCache.xml', 'default.cfg' -or $Path -match '[\\/]cfg[\\/][^\\/]+\.cfg$')
}

function Get-ChangeRecord {
    param([string]$BackupRoot)
    $folder = Join-Path $BackupRoot 'Changes'
    if (-not (Test-Path -LiteralPath $folder)) { return }
    foreach ($sub in Get-ChildItem -LiteralPath $folder -Directory | Sort-Object Name -Descending) {
        try { Read-ArcadeChange $sub.FullName } catch { Write-Warning "Could not read the change record $($sub.Name)" }
    }
}

# --- Estimate since delivery -------------------------------------------------

function Get-FileEvidence {
    # Judges files by date alone. Dates can mislead, so nothing here is called strong evidence.
    param([object[]]$File, [datetime]$Delivered, [int]$BatchSize = 25)
    $limit = $Delivered.Date.AddDays(1).ToString('yyyy-MM-dd HH:mm:ss')
    $later = @($File | Where-Object { $_ -and ($_.created -ge $limit -or $_.modified -ge $limit) })
    $days = @{}
    foreach ($f in $later) {
        $day = $f.modified; if ($f.created -ge $limit) { $day = $f.created }
        $day = $day.Substring(0, 10)
        if (-not $days.ContainsKey($day)) { $days[$day] = New-Object Collections.ArrayList }
        [void]$days[$day].Add($f)
    }
    foreach ($day in @($days.Keys | Sort-Object)) {
        $set = $days[$day].ToArray()
        if ($set.Count -ge $BatchSize) {
            [pscustomobject]@{ sure = 'weak'; kind = 'files'; date = $day; what = "$($set.Count) files added or changed on one day"
                why = 'So many at once suggests a maker update, an expansion, a copy or a program, not hand edits'; where = [IO.Path]::GetDirectoryName($set[0].key) + ' and others' }
            continue
        }
        foreach ($f in $set) {
            if ($f.created -ge $limit -and $f.modified -ge $limit) {
                $sure = 'medium'; $what = 'File made after delivery'; $why = 'Both of its dates are after delivery'
            }
            elseif ($f.created -ge $limit) {
                $sure = 'weak'; $what = 'Older file put here after delivery'; $why = 'It was made before delivery but arrived in this place later, for example by copying or an update'
            }
            else { $sure = 'medium'; $what = 'File edited after delivery'; $why = 'It was there at delivery and saved again later' }
            if (Test-ChangesByItself $f.key) { $sure = 'weak'; $why += '. This kind of file is also rewritten in normal use' }
            [pscustomobject]@{ sure = $sure; kind = 'files'; date = $day; what = $what; why = $why; where = $f.key }
        }
    }
}

function Get-DatedEvidence {
    # Programs, startup items, tasks and drives that carry a date of their own.
    param([object[]]$Item, [string]$Kind, [datetime]$Delivered)
    $limit = $Delivered.Date.AddDays(1).ToString('yyyy-MM-dd HH:mm:ss')
    foreach ($i in @($Item)) {
        if (-not $i -or -not $i.date -or $i.date -lt $limit) { continue }
        switch ($Kind) {
            'programs' { $sure = 'medium'; $what = 'Program installed or updated'; $why = 'Windows records this date. An automatic update can reset it' }
            'startup' { $sure = 'medium'; $what = 'Startup item added'; $why = 'The shortcut was made after delivery' }
            'tasks' { $sure = 'medium'; $what = 'Scheduled task added'; $why = 'The task records this date. Programs add tasks too' }
            'drives' { $sure = 'medium'; $what = 'Drive set up'; $why = 'The drive seems to have been formatted after delivery. It may be yours or a maker expansion' }
        }
        $detail = $i.value
        if ($Kind -eq 'startup') { $detail = '' }
        [pscustomobject]@{ sure = $sure; kind = $Kind; date = $i.date.Substring(0, 10); what = $what; why = $why; where = $i.key; detail = $detail }
    }
}

# --- Access modes ------------------------------------------------------------

$script:ModeFile = 'ARCADE-MODE.json'
$script:ModeName = @{ look = 'Look only'; folders = 'Chosen folders'; full = 'Full PC' }

function Get-ArcadeMode {
    # Anything missing, expired or damaged means Look only.
    param([string]$BackupRoot)
    $result = [pscustomobject]@{ mode = 'look'; name = 'Look only'; folders = @(); until = ''; originalDrives = @(); note = 'No setup has been done yet.' }
    $path = Join-Path $BackupRoot $script:ModeFile
    if (-not (Test-Path -LiteralPath $path)) { return $result }
    try {
        $saved = Read-Json $path
        if (-not $script:ModeName.ContainsKey([string]$saved.mode)) { throw 'unknown mode' }
        $result.originalDrives = @($saved.originalDrives | Where-Object { $_ })
        $result.note = ''
        if ($saved.until) {
            $end = [datetime]::ParseExact($saved.until, 'yyyy-MM-dd HH:mm:ss', [Globalization.CultureInfo]::InvariantCulture)
            if ((Get-Date) -ge $end) {
                $result.note = "$($script:ModeName[$saved.mode]) ended at $($saved.until)."
                return $result
            }
        }
        $result.mode = $saved.mode
        $result.name = $script:ModeName[$saved.mode]
        $result.until = $saved.until
        $result.folders = @($saved.folders | Where-Object { $_ })
    }
    catch { $result.mode = 'look'; $result.name = 'Look only'; $result.folders = @(); $result.note = 'The saved mode could not be read, so Look only applies.' }
    return $result
}

function Save-ArcadeMode {
    param([string]$BackupRoot, [ValidateSet('look', 'folders', 'full')][string]$Mode, [string[]]$Folder, [string]$Until, [string[]]$OriginalDrive)
    if (-not (Test-Path -LiteralPath $BackupRoot)) { New-Item -ItemType Directory -Path $BackupRoot -Force | Out-Null }
    Write-Json ([pscustomobject]@{
            mode = $Mode; folders = @($Folder | Where-Object { $_ }); until = $Until
            originalDrives = @($OriginalDrive | Where-Object { $_ }); set = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
        }) (Join-Path $BackupRoot $script:ModeFile)
    $detail = $script:ModeName[$Mode]
    if ($Until) { $detail += ", until $Until" }
    Add-ArcadeLog -BackupRoot $BackupRoot -Kind 'access mode' -What "Access set to $detail" -Where $Folder -Basis 'recorded by the toolkit'
}

function Assert-ModeAllows {
    param([string]$BackupRoot, [string[]]$Path)
    $mode = Get-ArcadeMode $BackupRoot
    $how = 'The owner can change this by running SETUP.cmd in the toolkit folder. Do not change it for them.'
    if ($mode.mode -eq 'look') { throw "Refused: the arcade is in Look only mode, so nothing can be changed. $($mode.note) $how" }
    if ($mode.mode -eq 'folders') {
        foreach ($p in $Path) {
            if (@($mode.folders | Where-Object { Test-IsInside $p $_ }).Count -eq 0) {
                throw "Refused: $p is outside the folders the owner chose ($($mode.folders -join '; ')). $how"
            }
        }
    }
}

function Assert-FolderChoice {
    param([string]$Folder, [string[]]$OriginalDrive)
    Assert-FullPath $Folder
    if (-not (Test-Path -LiteralPath $Folder -PathType Container)) { throw "That folder was not found: $Folder" }
    Assert-NoLink $Folder
    $full = [IO.Path]::GetFullPath($Folder)
    $root = [IO.Path]::GetPathRoot($full)
    foreach ($protected in @($env:SystemRoot, $env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:ProgramData)) {
        if ($protected -and ((Test-IsInside $full $protected) -or (Test-IsInside $protected $full))) {
            throw "That includes parts of Windows. Choose a smaller folder: $Folder"
        }
    }
    if ($root -eq $full -and @($OriginalDrive) -contains $root.Substring(0, 1)) {
        throw "That is a whole drive that came with your arcade. Choose a folder inside it: $Folder"
    }
}

function Find-ArcadeBackupRoot {
    foreach ($drive in [IO.DriveInfo]::GetDrives()) {
        if ($drive.DriveType -ne [IO.DriveType]::Fixed -or -not $drive.IsReady) { continue }
        $path = Join-Path $drive.RootDirectory.FullName 'Arcade-Backups'
        if (Test-Path -LiteralPath (Join-Path $path $script:ModeFile)) { $path }
    }
}

function Read-Choice {
    # Asks until the answer fits. Gives up after a few tries, so nothing is chosen by accident.
    param([scriptblock]$Ask, [string]$Question, [scriptblock]$Check, [string]$Default)
    foreach ($try in 1..5) {
        $answer = [string](& $Ask $Question)
        $answer = $answer.Trim().Trim('"')
        if (-not $answer -and $Default) { $answer = $Default }
        try { return (& $Check $answer) }
        catch { Write-Host "  $($_.Exception.Message)" -ForegroundColor Yellow }
    }
    throw 'Setup stopped without changing anything. You can run it again at any time.'
}

function Invoke-ArcadeSetup {
    # The questions the owner sees. $Ask is a script block, so the tests can answer them.
    param([scriptblock]$Ask)
    $line = '-' * 64
    Write-Host $line
    Write-Host 'ARCADE SETUP: you decide what the AI agent may do'
    Write-Host $line
    Write-Host 'This takes about two minutes. It does not change your games or settings.'
    Write-Host 'It saves your answers in one folder. Press Ctrl+C to stop at any time.'
    Write-Host ''

    Write-Host 'Your drives:'
    foreach ($d in [IO.DriveInfo]::GetDrives()) {
        if ($d.DriveType -eq [IO.DriveType]::Fixed -and $d.IsReady) {
            Write-Host ("  {0}  {1}  {2:N0} GB free" -f $d.Name, $d.VolumeLabel, ($d.AvailableFreeSpace / 1GB))
        }
    }
    Write-Host ''
    Write-Host '1 of 3. WHICH DRIVES CAME WITH THE ARCADE?'
    Write-Host 'New things will be kept off these where possible. Not sure? List every drive you did not add yourself.'
    $drives = @(Read-Choice $Ask 'Type the letters, for example C D E' {
            param($a)
            $letters = @([regex]::Matches($a.ToUpperInvariant(), '[A-Z]') | ForEach-Object { $_.Value } | Select-Object -Unique)
            if ($letters.Count -eq 0 -or $a -notmatch '^[A-Za-z:\\,;\s]+$' -or $a -match '[A-Za-z]{2,}') { throw 'Please type drive letters with spaces between them, for example C D.' }
            $letters
        })

    Write-Host ''
    Write-Host '2 of 3. WHERE SHOULD BACKUPS AND NOTES GO?'
    Write-Host 'A drive you added yourself is best. Then your backups survive if an original drive fails.'
    $known = @(Find-ArcadeBackupRoot)
    $default = ''; $hint = 'Type a folder, for example P:\Arcade-Backups'
    if ($known.Count -eq 1) { $default = $known[0]; $hint = "Press Enter for $default, or type another folder" }
    $root = Read-Choice $Ask $hint {
        param($a)
        $full = Resolve-BackupRoot $a
        if (-not (Test-Path -LiteralPath ([IO.Path]::GetPathRoot($full)))) { throw "There is no such drive: $a" }
        $full
    } $default
    if ($drives -contains $root.Substring(0, 1)) {
        Write-Host '  Note: that drive came with the arcade. It works, but a drive of your own is safer.' -ForegroundColor Yellow
    }

    Write-Host ''
    Write-Host '3 of 3. HOW MUCH MAY THE AGENT DO?'
    Write-Host ''
    Write-Host '  1  LOOK ONLY  (a good place to start)'
    Write-Host '     It can check the arcade, explain problems and save backups and reports'
    Write-Host '     in your backup folder. It changes nothing on the arcade.'
    Write-Host ''
    Write-Host '  2  CHOSEN FOLDERS'
    Write-Host '     It can also change files, but only in folders you name. Good for buttons,'
    Write-Host '     playlists and menu repairs.'
    Write-Host ''
    Write-Host '  3  FULL PC'
    Write-Host '     For drivers, Windows settings and maker updates. For one job, or until you'
    Write-Host '     change it back.'
    Write-Host ''
    Write-Host '  In every mode it must ask before each change, save a copy first and give you an undo.'
    $choice = Read-Choice $Ask 'Type 1, 2 or 3, or press Enter for 1' { param($a) if ($a -notin '1', '2', '3') { throw 'Please type 1, 2 or 3.' }; $a } '1'

    $mode = 'look'; $folders = @(); $until = ''; $lasts = 'until you change it'
    if ($choice -eq '2') {
        $mode = 'folders'
        Write-Host ''
        Write-Host 'WHICH FOLDERS? Subfolders are included. Common choices:'
        try { Write-Host "  $(Join-Path (Resolve-LaunchBox '') 'Data')   (menus, playlists and LaunchBox settings)" } catch { Write-Host '  the Data folder inside LaunchBox   (menus, playlists and settings)' }
        Write-Host '  the folder of the emulator you want help with   (buttons and picture)'
        Write-Host '  a folder on your own drive   (new games and tools)'
        $folders = @(Read-Choice $Ask 'Type the folders. Put a | between them if there is more than one' {
                param($a)
                $list = @(Split-PathList $a)
                if ($list.Count -eq 0) { throw 'Please type at least one folder.' }
                foreach ($f in $list) { Assert-FolderChoice $f $drives }
                $list | ForEach-Object { [IO.Path]::GetFullPath($_) }
            })
    }
    if ($choice -eq '3') {
        $mode = 'full'
        Write-Host ''
        Write-Host 'FOR HOW LONG?'
        Write-Host '  1  For one job. It goes back to Look only by itself after 4 hours  (suggested)'
        Write-Host '  2  Until I change it. For owners who are used to working with AI agents'
        $long = Read-Choice $Ask 'Type 1 or 2, or press Enter for 1' { param($a) if ($a -notin '1', '2') { throw 'Please type 1 or 2.' }; $a } '1'
        if ($long -eq '1') { $until = (Get-Date).AddHours(4).ToString('yyyy-MM-dd HH:mm:ss'); $lasts = "until $until, then Look only" }
        Write-Host '  Before big jobs, have a full image of the Windows drive. Ask the agent about backup layer 3.' -ForegroundColor Yellow
    }

    Write-Host ''
    Write-Host $line
    Write-Host "  The agent may:       $($script:ModeName[$mode])"
    foreach ($f in $folders) { Write-Host "    in this folder:    $f" }
    Write-Host "  This lasts:          $lasts"
    Write-Host "  Backups and notes:   $root"
    Write-Host "  Came with arcade:    $($drives -join ' ')"
    Write-Host $line
    $yes = [string](& $Ask 'Type YES to save this, or press Enter to stop')
    if ($yes.Trim() -ne 'YES') { throw 'Nothing was saved. You can run setup again at any time.' }
    Save-ArcadeMode $root $mode $folders $until $drives

    Write-Host ''
    Write-Host 'Saved. Two things to do next:' -ForegroundColor Green
    Write-Host '  1. Check your AI app''s own permission setting. It is the stronger lock.'
    Write-Host '     docs\permissions.md in the toolkit shows where to find it.'
    Write-Host '  2. Open the toolkit folder in your AI app and paste this:'
    Write-Host ''
    Write-Host "     Read AGENTS.md and follow it. My backup folder is $root."
    Write-Host '     Tell me which mode you are in, then give my arcade a checkup.'
    Write-Host ''
    Write-Host 'Run setup again whenever you want to change your mind.'
    return $root
}

Export-ModuleMember -Function *
