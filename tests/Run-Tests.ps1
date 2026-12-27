# Tests the safety scripts on a practice copy in a temporary folder. Touches nothing else.
# Run: powershell -NoProfile -ExecutionPolicy Bypass -File tests\Run-Tests.ps1
$ErrorActionPreference = 'Stop'
$scripts = Join-Path (Join-Path (Join-Path (Split-Path $PSScriptRoot) 'skills') 'arcade-safety') 'scripts'
$engine = (Get-Process -Id $PID).Path
$temp = [IO.Path]::GetTempPath().TrimEnd('\', '/')
if ($env:RUNNER_TEMP) { $temp = $env:RUNNER_TEMP }
$root = Join-Path $temp ('arcade kit [test] ' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$plain = Join-Path $temp ('arcade-kit-link-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$lb = Join-Path $root 'LaunchBox'; $data = Join-Path $lb 'Data'; $bak = Join-Path $root 'Backups'
$script:passed = 0; $script:failed = 0; $script:out = ''; $script:code = 0

function Run([string]$Name, [string[]]$Arguments) {
    $all = @('-NoProfile')
    if ($env:OS -eq 'Windows_NT') { $all += @('-ExecutionPolicy', 'Bypass') }
    $all += @('-File', (Join-Path $scripts $Name)) + $Arguments
    $script:out = (& $engine @all 2>&1 | Out-String); $script:code = $LASTEXITCODE
}
$script:clock = [Diagnostics.Stopwatch]::StartNew()
function Check([string]$What, [bool]$Ok) {
    if ($Ok) { $script:passed++; "ok    $What ($([int]$clock.Elapsed.TotalSeconds)s)" }
    else { $script:failed++; "FAIL  $What`n      exit $($script:code): $($script:out)" }
}
function Put([string]$Path, [string]$Text) {
    New-Item -ItemType Directory -Force -Path ([IO.Path]::GetDirectoryName($Path)) | Out-Null
    [IO.File]::WriteAllText($Path, $Text)
}
function Has([string]$Pattern) { return $script:out -match $Pattern }
function ChangeFolder { return ([regex]::Match($script:out, 'Change folder: (.+)').Groups[1].Value).Trim() }
function Text([string]$Path) { return [IO.File]::ReadAllText($Path) }

try {
    Import-Module (Join-Path $scripts 'ArcadeKit.psm1') -Force
    foreach ($b in 'Backups', 'Backups2', 'Backups3') { Save-ArcadeMode (Join-Path $root $b) 'full' @() '' @() }
    foreach ($n in 'Settings', 'GameControllers', 'InputBindings') { Put (Join-Path $data "$n.xml") "<LaunchBox><$n>good</$n></LaunchBox>" }
    Put (Join-Path (Join-Path $data 'Platforms') 'Arcade [1].xml') ('<LaunchBox>' + ('<Game/>' * 500) + '</LaunchBox>')
    $settings = Join-Path $data 'Settings.xml'; $controllers = Join-Path $data 'GameControllers.xml'

    '-- checking and backing up'
    Run 'Test-LaunchBoxData.ps1' @('-LaunchBox', $lb)
    Check 'healthy data passes' ($code -eq 0 -and (Has '4 files checked, 0 damaged'))
    Run 'Backup-LaunchBoxData.ps1' @('-LaunchBox', $lb, '-BackupRoot', $bak)
    Check 'healthy data is backed up' ($code -eq 0 -and (Has 'checked 4 files'))
    $good = @(Get-ChildItem -LiteralPath (Join-Path $bak 'LaunchBox-Data') -Directory)[0].FullName
    Check 'backup keeps subfolders and names with brackets' (Test-Path -LiteralPath (Join-Path (Join-Path (Join-Path $good 'files') 'Platforms') 'Arcade [1].xml'))
    Run 'Backup-LaunchBoxData.ps1' @('-LaunchBox', $lb, '-BackupRoot', (Join-Path $lb 'Mine'))
    Check 'backup inside LaunchBox is refused' ($code -eq 1 -and (Has 'inside LaunchBox'))
    Run 'Backup-LaunchBoxData.ps1' @('-LaunchBox', $lb)
    Check 'backup without a destination is refused' ($code -eq 1)

    '-- damaged files'
    [IO.File]::WriteAllBytes($settings, (New-Object byte[] 4096))
    Put $controllers '<LaunchBox><unfinished>'
    Run 'Test-LaunchBoxData.ps1' @('-LaunchBox', $lb)
    Check 'blanked and cut-off files are both found' ($code -eq 2 -and (Has '2 damaged') -and (Has 'zero bytes'))
    Run 'Backup-LaunchBoxData.ps1' @('-LaunchBox', $lb, '-BackupRoot', $bak)
    Check 'damaged data is not stored as a good backup' ($code -eq 1 -and @(Get-ChildItem -LiteralPath (Join-Path $bak 'LaunchBox-Data')).Count -eq 1)
    Run 'Backup-LaunchBoxData.ps1' @('-LaunchBox', $lb, '-BackupRoot', $bak, '-Evidence')
    Check 'damaged state can be saved as evidence' ($code -eq 0 -and (Test-Path -LiteralPath (Join-Path $bak 'LaunchBox-Evidence')))

    '-- restoring'
    $from = Join-Path $good 'files'
    $restore = @('-LaunchBox', $lb, '-BackupRoot', $bak, '-From', $from)
    Put (Join-Path $data 'InputBindings.xml') '<LaunchBox>newer</LaunchBox>'
    Run 'Restore-LaunchBoxData.ps1' $restore
    Check 'restore only previews by default' ($code -eq 0 -and (Has 'only the plan') -and (Get-Item -LiteralPath $settings).Length -eq 4096)
    $badSource = Join-Path $root 'bad'; Put (Join-Path $badSource 'Settings.xml') ''
    Run 'Restore-LaunchBoxData.ps1' @('-LaunchBox', $lb, '-BackupRoot', $bak, '-From', $badSource, '-File', 'Settings.xml', '-Apply')
    Check 'a damaged backup copy is refused' ($code -eq 1 -and (Has 'also damaged') -and (Get-Item -LiteralPath $settings).Length -eq 4096)
    Run 'Restore-LaunchBoxData.ps1' ($restore + @('-File', '../../secret.xml', '-Apply'))
    Check 'restore cannot leave the Data folder' ($code -eq 1 -and (Has 'outside the Data folder'))
    Run 'Restore-LaunchBoxData.ps1' ($restore + '-Apply')
    Check 'both damaged files are restored' ($code -eq 0 -and (Text $settings) -match 'good' -and (Text $controllers) -match 'good')
    Check 'a healthy newer file is left alone' ((Text (Join-Path $data 'InputBindings.xml')) -match 'newer')

    '-- tracked changes and undo'
    $cfg = Join-Path $root 'mame cfg,1.cfg'; $new = Join-Path $root 'new.xml'; Put $cfg 'old buttons'
    $start = @('-BackupRoot', $bak, '-Reason', 'Fix MK buttons, player 1!', '-Path', $cfg, '-NewPath', $new)
    Run 'Start-ArcadeChange.ps1' $start
    $c = ChangeFolder
    Check 'a change starts, with an undo file' ($code -eq 0 -and (Test-Path -LiteralPath (Join-Path $c 'UNDO.cmd')))
    Put $cfg 'new buttons'; Put $new '<a/>'
    Run 'Complete-ArcadeChange.ps1' @('-ChangeFolder', $c)
    Check 'the change is recorded' ($code -eq 0 -and (Has 'created') -and (Has 'changed'))
    Run 'Undo-ArcadeChange.ps1' @('-ChangeFolder', $c)
    Check 'undo only previews by default' ($code -eq 0 -and (Text $cfg) -eq 'new buttons')
    Put $cfg 'changed later by a game'
    Run 'Undo-ArcadeChange.ps1' @('-ChangeFolder', $c, '-Apply')
    Check 'undo stops if a file changed again since' ($code -eq 3 -and (Text $cfg) -eq 'changed later by a game')
    $saved = @(Get-ChildItem -LiteralPath (Join-Path $c 'before'))[0].FullName
    Put $saved 'tampered'
    Run 'Undo-ArcadeChange.ps1' @('-ChangeFolder', $c, '-Apply', '-Force')
    Check 'undo stops if its saved copy is damaged' ($code -eq 1 -and (Text $cfg) -eq 'changed later by a game')
    Put $saved 'old buttons'
    $scriptsBefore = $scripts; $scripts = Join-Path $c 'tool'
    Run 'Undo-ArcadeChange.ps1' @('-ChangeFolder', $c, '-Apply', '-Force')
    $scripts = $scriptsBefore
    Check 'the undo stored with the change works by itself' ($code -eq 0 -and (Text $cfg) -eq 'old buttons' -and -not (Test-Path -LiteralPath $new))
    $kept = @(Get-ChildItem -LiteralPath $c -Recurse -File | Where-Object { $_.DirectoryName -match 'before-undo' })
    Check 'undo keeps what it replaced' ($kept.Count -eq 2)
    Run 'Undo-ArcadeChange.ps1' @('-ChangeFolder', $c, '-Apply')
    Check 'undoing twice does nothing' ($code -eq 0 -and (Has 'nothing to undo'))

    if ($env:OS -eq 'Windows_NT') {
        Put $cfg 'first'
        Run 'Start-ArcadeChange.ps1' @('-BackupRoot', $bak, '-Reason', 'double-click undo', '-Path', $cfg)
        $undo = Join-Path (ChangeFolder) 'UNDO.cmd'
        Put $cfg 'second'
        $script:out = ('no' | & $undo | Out-String)
        Check 'UNDO.cmd does nothing without YES' ((Text $cfg) -eq 'second' -and (Has 'Nothing was changed'))
        $script:out = ('YES' | & $undo | Out-String)
        Check 'UNDO.cmd puts the file back after YES' ((Text $cfg) -eq 'first')
    }

    '-- refusals'
    Run 'Start-ArcadeChange.ps1' @('-BackupRoot', $bak, '-Reason', 'x', '-Path', $data)
    Check 'a whole folder is refused' ($code -eq 1 -and (Has 'is a folder'))
    Run 'Start-ArcadeChange.ps1' @('-BackupRoot', $bak, '-Reason', 'x', '-Path', (Join-Path $root 'typo.cfg'))
    Check 'a file that does not exist is refused' ($code -eq 1)
    $me = (Get-Process -Id $PID).ProcessName
    Run 'Start-ArcadeChange.ps1' @('-BackupRoot', $bak, '-Reason', 'x', '-Path', $cfg, '-MustBeClosed', "other|$me")
    Check 'work is refused while a named program is open' ($code -eq 1 -and (Has 'is running'))
    if ($env:SystemRoot) {
        Run 'Start-ArcadeChange.ps1' @('-BackupRoot', $bak, '-Reason', 'x', '-Path', (Join-Path $env:SystemRoot 'win.ini'))
        Check 'a Windows file is refused' ($code -eq 1 -and (Has 'belongs to Windows'))
        $linkType = 'Junction'
    }
    else { $linkType = 'SymbolicLink' }
    # New-Item cannot make a link to a path with brackets, so this uses a plain folder.
    $real = Join-Path $plain 'real'; $link = Join-Path $plain 'link'; Put (Join-Path $real 'Settings.xml') '<a/>'
    New-Item -ItemType $linkType -Path $link -Value $real -ErrorAction SilentlyContinue | Out-Null
    if (Test-Path -LiteralPath (Join-Path $link 'Settings.xml')) {
        Run 'Start-ArcadeChange.ps1' @('-BackupRoot', $bak, '-Reason', 'x', '-Path', (Join-Path $link 'Settings.xml'))
        Check 'a path through a link is refused' ($code -eq 1 -and (Has 'is a link'))
    }
    else { 'skip  a path through a link (could not make a link here)' }

    '-- keeping the right backups'
    1..4 | ForEach-Object { Run 'Backup-LaunchBoxData.ps1' @('-LaunchBox', $lb, '-BackupRoot', $bak, '-Keep', '1') }
    $sets = Join-Path $bak 'LaunchBox-Data'
    Check 'at least 3 backups are always kept' ($code -eq 0 -and @(Get-ChildItem -LiteralPath $sets).Count -eq 3)
    Put (Join-Path (Join-Path $data 'Platforms') 'Arcade [1].xml') '<LaunchBox/>'
    Run 'Backup-LaunchBoxData.ps1' @('-LaunchBox', $lb, '-BackupRoot', $bak, '-Keep', '1')
    Check 'a suspiciously small backup removes nothing' ($code -eq 0 -and (Has 'less than half') -and @(Get-ChildItem -LiteralPath $sets).Count -eq 4)

    '-- emulator settings'
    $emu = Join-Path $root 'MAME'; Put (Join-Path (Join-Path $emu 'cfg') 'a.cfg') 'x'; Put (Join-Path $emu 'game.zip') 'rom'
    Run 'Backup-ArcadeSettings.ps1' @('-Folder', $emu, '-BackupRoot', $bak)
    Check 'settings are copied and games are not' ($code -eq 0 -and (Has 'checked 1 settings'))
    Run 'Backup-ArcadeSettings.ps1' @('-Folder', $root, '-BackupRoot', $bak)
    Check 'a folder that holds the backups is refused' ($code -eq 1 -and (Has 'copy itself'))

    $nvram = Join-Path $emu 'nvram'; Put (Join-Path (Join-Path $nvram 'game1') 'eeprom') 'scores'
    Run 'Backup-ArcadeSettings.ps1' @('-Folder', $nvram, '-BackupRoot', $bak)
    Check 'files with no extension are skipped unless asked for' ($code -eq 1 -and (Has 'nothing to back up'))
    Run 'Backup-ArcadeSettings.ps1' @('-Folder', $nvram, '-BackupRoot', $bak, '-AllTypes')
    Check 'score files with no extension are copied with -AllTypes' ($code -eq 0 -and (Has 'checked 1 settings'))

    '-- after an update'
    $one = Join-Path $root 'one.cfg'; $two = Join-Path $root 'two.cfg'; $three = Join-Path $root 'three.cfg'
    foreach ($f in $one, $two, $three) { Put $f 'vendor' }
    $bak2 = Join-Path $root 'Backups2'
    Run 'Get-ArcadeChangeStatus.ps1' @('-BackupRoot', $bak2)
    Check 'no changes is reported plainly' ($code -eq 0 -and (Has 'No tracked changes'))
    Run 'Start-ArcadeChange.ps1' @('-BackupRoot', $bak2, '-Reason', 'mine', '-Path', "$one|$two|$three")
    $c = ChangeFolder
    foreach ($f in $one, $two, $three) { Put $f 'mine' }
    Run 'Complete-ArcadeChange.ps1' @('-ChangeFolder', $c)
    Put $two 'vendor'; Put $three 'vendor, newer'
    Run 'Get-ArcadeChangeStatus.ps1' @('-BackupRoot', $bak2)
    Check 'kept, lost and altered changes are told apart' ($code -eq 0 -and (Has 'still in place .*one.cfg') -and (Has 'LOST: back .*two.cfg') -and (Has 'CHECK: .*three.cfg') -and (Has '2 file\(s\) to look at'))
    Run 'Undo-ArcadeChange.ps1' @('-ChangeFolder', $c, '-Apply', '-Force')
    Run 'Get-ArcadeChangeStatus.ps1' @('-BackupRoot', $bak2)
    Check 'a change undone on purpose is not called lost' ((Has 'undone on purpose .*one.cfg') -and (Has ' 0 file\(s\) to look at'))

    Run 'Backup-LaunchBoxData.ps1' @('-LaunchBox', $lb, '-BackupRoot', $bak2)
    $before = @(Get-ChildItem -LiteralPath (Join-Path $bak2 'LaunchBox-Data') -Directory)[0].FullName
    $before2 = $before
    Put $settings '<LaunchBox>vendor</LaunchBox>'; Remove-Item -LiteralPath $controllers
    Put (Join-Path (Join-Path $data 'Platforms') 'New [2].xml') '<LaunchBox/>'
    Run 'Compare-ArcadeBackup.ps1' @('-Backup', $before, '-LaunchBox', $lb)
    Check 'different, missing and new files are listed' ($code -eq 0 -and (Has 'Different now: 1\s') -and (Has 'Gone now: 1\s') -and (Has 'New since the backup: 1\s') -and (Has 'New \[2\]'))
    Put $controllers '<LaunchBox/>'
    Remove-Item -LiteralPath (Join-Path (Join-Path $data 'Platforms') 'New [2].xml')
    Run 'Backup-ArcadeSettings.ps1' @('-Folder', "$emu|$nvram", '-BackupRoot', $bak2)
    $before = @(Get-ChildItem -LiteralPath (Join-Path $bak2 'Settings') -Directory)[0].FullName
    Put (Join-Path (Join-Path $emu 'cfg') 'a.cfg') 'vendor'
    Run 'Compare-ArcadeBackup.ps1' @('-Backup', $before)
    Check 'a changed emulator setting is found' ($code -eq 0 -and (Has 'Different now: 1\s') -and (Has 'a.cfg'))
    Run 'Compare-ArcadeBackup.ps1' @('-Backup', $root)
    Check 'a folder that is not a backup is refused' ($code -eq 1)

    '-- audit log'
    $bak3 = Join-Path $root 'Backups3'
    $mine = Join-Path $emu 'mine.ini'; $other = Join-Path $emu 'other.ini'; $keep = Join-Path $emu 'keep.ini'
    foreach ($f in $mine, $other, $keep) { Put $f 'vendor' }
    Run 'Compare-ArcadeBaseline.ps1' @('-BackupRoot', $bak3)
    Check 'comparing without a starting point is refused' ($code -eq 1 -and (Has 'No starting point'))
    Run 'Save-ArcadeBaseline.ps1' @('-LaunchBox', $lb, '-Folder', $emu, '-BackupRoot', $bak3, '-Name', 'as delivered')
    Check 'a starting point is saved' ($code -eq 0 -and (Has 'Saved a starting point'))
    Run 'Compare-ArcadeBaseline.ps1' @('-BackupRoot', $bak3)
    Check 'nothing changed means nothing to explain' ($code -eq 0 -and (Has 'NOT EXPLAINED, ask the owner: 0\s'))
    Run 'Start-ArcadeChange.ps1' @('-BackupRoot', $bak3, '-Reason', 'Swap punch', '-Path', $mine)
    $c = ChangeFolder; Put $mine 'mine'
    Run 'Complete-ArcadeChange.ps1' @('-ChangeFolder', $c)
    Put $other 'by hand'; Put $settings '<LaunchBox>by hand</LaunchBox>'
    Put (Join-Path (Join-Path $data 'Platforms') 'Arcade [1].xml') '<LaunchBox><played/></LaunchBox>'
    Run 'Compare-ArcadeBaseline.ps1' @('-BackupRoot', $bak3)
    Check 'a toolkit change is explained' ((Has 'mine.ini  <- toolkit change: Swap punch') -and (Has 'Explained: 1\s'))
    Check 'changes by hand are listed as not explained' ((Has 'NOT EXPLAINED, ask the owner: 2\s') -and (Has 'other.ini') -and (Has 'Settings.xml'))
    Check 'files that change in play are kept apart' (Has 'normal use, but not certain: 1\s')
    Run 'Add-ArcadeLogEntry.ps1' @('-BackupRoot', $bak3, '-Kind', 'manual-change', '-What', 'Owner set the volume', '-Where', $other, '-Basis', 'owner confirmed', '-Happened', '2026-01-31')
    Check 'an entry can be added by hand' ($code -eq 0)
    Run 'Compare-ArcadeBaseline.ps1' @('-BackupRoot', $bak3)
    Check 'a logged change is then explained' ((Has 'other.ini  <- logged: Owner set the volume') -and (Has 'NOT EXPLAINED, ask the owner: 1\s'))
    Run 'Undo-ArcadeChange.ps1' @('-ChangeFolder', $c, '-Apply')
    Run 'Show-ArcadeLog.ps1' @('-BackupRoot', $bak3)
    Check 'the log shows the change, the undo and the entry in order' ($code -eq 0 -and $out -match '(?s)\[access mode\].*\[baseline\].*\[change started\] Swap punch.*\[change\] Swap punch.*\[manual-change\] Owner set.*\[undo\] Undid: Swap punch')
    Check 'the readable copy matches' ((Text (Join-Path (Join-Path $bak3 'Audit') 'AUDIT-LOG.txt')) -match 'Undid: Swap punch')
    [IO.File]::AppendAllText((Join-Path (Join-Path $bak3 'Audit') 'audit-log.jsonl'), "{broken`r`n")
    Run 'Show-ArcadeLog.ps1' @('-BackupRoot', $bak3)
    Check 'a damaged log line is reported and hides nothing' ($code -eq 0 -and (Has 'could not be read') -and (Has 'Undid: Swap punch'))
    Run 'Start-ArcadeChange.ps1' @('-BackupRoot', $bak3, '-Reason', 'Move me', '-Path', $keep)
    $c = ChangeFolder; Put $keep 'mine'
    $moved = Join-Path $root 'moved'; Move-Item -LiteralPath $c -Destination $moved
    Run 'Undo-ArcadeChange.ps1' @('-ChangeFolder', $moved, '-Apply')
    Check 'undo still works when it cannot reach the log, and says so' ($code -eq 0 -and (Text $keep) -eq 'vendor' -and (Has 'not added to the audit log'))

    '-- since delivery'
    Import-Module (Join-Path $scripts 'ArcadeKit.psm1') -Force
    function F([string]$Name, [string]$Created, [string]$Modified) { [pscustomobject]@{ key = "C:\A\$Name"; value = $null; created = "$Created 12:00:00"; modified = "$Modified 12:00:00" } }
    $arrived = [datetime]'2026-02-01'
    $sample = @((F 'shipped.ini' '2026-01-05' '2026-01-05'), (F 'arrival-day.ini' '2026-02-01' '2026-02-01'), (F 'edited.ini' '2026-01-05' '2026-03-01'),
        (F 'copied.ini' '2026-03-02' '2025-01-01'), (F 'made.ini' '2026-03-03' '2026-03-03'), (F 'cfg\played.cfg' '2026-01-05' '2026-03-04'))
    $sample += 1..30 | ForEach-Object { F "update$_.ini" '2026-04-01' '2026-04-01' }
    $found = @(Get-FileEvidence $sample $arrived)
    $by = @{}; foreach ($x in $found) { $by[($x.where -replace '^.*\\', '')] = $x.sure }
    $script:out = ($found | Out-String)
    Check 'files from before or on the delivery day are not listed' (-not $by.ContainsKey('shipped.ini') -and -not $by.ContainsKey('arrival-day.ini'))
    Check 'edited and new files are medium evidence' ($by['edited.ini'] -eq 'medium' -and $by['made.ini'] -eq 'medium')
    Check 'copied and often rewritten files are weak evidence' ($by['copied.ini'] -eq 'weak' -and $by['played.cfg'] -eq 'weak')
    Check 'a big batch becomes one weak finding' ($found.Count -eq 5 -and @($found | Where-Object { $_.what -match '^30 files' -and $_.sure -eq 'weak' }).Count -eq 1)
    $programs = @([pscustomobject]@{ key = 'Old'; value = '1'; date = '2026-01-01 00:00:00' }, [pscustomobject]@{ key = 'New'; value = '2'; date = '2026-05-01 00:00:00' }, [pscustomobject]@{ key = 'Undated'; value = '3'; date = $null })
    $found = @(Get-DatedEvidence $programs 'programs' $arrived)
    Check 'only programs dated after delivery are listed' ($found.Count -eq 1 -and $found[0].where -eq 'New')
    Run 'Get-LikelyCustomization.ps1' @('-LaunchBox', $lb, '-Folder', $emu)
    Check 'without a date it helps the owner find one' ($code -eq 0 -and (Has 'When did the arcade arrive'))
    Run 'Get-LikelyCustomization.ps1' @('-LaunchBox', $lb, '-DeliveredOn', '31/01/2026')
    Check 'an unclear date is refused' ($code -eq 1 -and (Has 'yyyy-MM-dd'))
    $oldData = Join-Path $before2 'files'
    Run 'Get-LikelyCustomization.ps1' @('-LaunchBox', $lb, '-Folder', $emu, '-DeliveredOn', '2020-01-01', '-OldData', $oldData, '-BackupRoot', $bak3, '-Save')
    $csv = @(Get-ChildItem -LiteralPath (Join-Path $bak3 'Audit') -Filter 'since-delivery_*.csv')
    Check 'an old copy gives strong evidence, and the list is saved' ($code -eq 0 -and (Has 'Evidence is strong: [1-9]') -and (Has 'Settings.xml') -and $csv.Count -eq 1)
    if ($env:OS -eq 'Windows_NT') {
        $script:out
        Check 'Windows parts were all read' (-not (Has 'NOT CHECKED: (startup|tasks|programs|drives|settings)'))
    }

    '-- access modes'
    $bak4 = Join-Path $root 'Backups4'; $inside = Join-Path $emu 'in.ini'; $outside = Join-Path $root 'out.ini'
    Put $inside 'x'; Put $outside 'x'
    $tryIn = @('-BackupRoot', $bak4, '-Reason', 'x', '-Path', $inside); $tryOut = @('-BackupRoot', $bak4, '-Reason', 'x', '-Path', $outside)
    Run 'Get-ArcadeMode.ps1' @('-BackupRoot', $bak4)
    Check 'without setup the mode is Look only' ($code -eq 0 -and (Has 'Look only'))
    Run 'Start-ArcadeChange.ps1' $tryIn
    Check 'Look only refuses a change' ($code -eq 1 -and (Has 'Look only') -and (Has 'SETUP.cmd'))
    Run 'Backup-LaunchBoxData.ps1' @('-LaunchBox', $lb, '-BackupRoot', $bak4)
    Check 'Look only still allows backups' ($code -eq 0)
    $copy = Join-Path @(Get-ChildItem -LiteralPath (Join-Path $bak4 'LaunchBox-Data') -Directory)[0].FullName 'files'
    $was = Text $settings
    Run 'Restore-LaunchBoxData.ps1' @('-LaunchBox', $lb, '-BackupRoot', $bak4, '-From', $copy, '-File', 'Settings.xml', '-Apply')
    Check 'Look only refuses a restore' ($code -eq 1 -and (Has 'Look only') -and (Text $settings) -eq $was)
    Save-ArcadeMode $bak4 'folders' @($emu) '' @()
    Run 'Start-ArcadeChange.ps1' $tryOut
    Check 'Chosen folders refuses a file outside them' ($code -eq 1 -and (Has 'outside the folders'))
    Run 'Start-ArcadeChange.ps1' @('-BackupRoot', $bak4, '-Reason', 'x', '-Path', "$inside|$outside")
    Check 'one file outside stops the whole change' ($code -eq 1)
    Run 'Start-ArcadeChange.ps1' @('-BackupRoot', $bak4, '-Reason', 'x', '-Path', (Join-Path (Join-Path $emu '..') 'out.ini'))
    Check 'a path cannot climb out of a chosen folder' ($code -eq 1 -and (Has 'outside the folders'))
    Run 'Start-ArcadeChange.ps1' $tryIn
    Check 'Chosen folders allows a file inside them' ($code -eq 0)
    $c = ChangeFolder; Put $inside 'y'
    Run 'Complete-ArcadeChange.ps1' @('-ChangeFolder', $c)
    Run 'Set-ArcadeMode.ps1' @('-BackupRoot', $bak4, '-LookOnly')
    Check 'an agent can always lower the access' ($code -eq 0 -and (Get-ArcadeMode $bak4).mode -eq 'look')
    Run 'Undo-ArcadeChange.ps1' @('-ChangeFolder', $c, '-Apply')
    Check 'undo works in Look only' ($code -eq 0 -and (Text $inside) -eq 'x')
    Save-ArcadeMode $bak4 'full' @() (Get-Date).AddMinutes(5).ToString('yyyy-MM-dd HH:mm:ss') @()
    Run 'Start-ArcadeChange.ps1' $tryOut
    Check 'Full PC works until its time is up' ($code -eq 0)
    Save-ArcadeMode $bak4 'full' @() (Get-Date).AddMinutes(-1).ToString('yyyy-MM-dd HH:mm:ss') @()
    Run 'Start-ArcadeChange.ps1' $tryOut
    Check 'then it goes back to Look only' ($code -eq 1 -and (Has 'ended at'))
    Put (Join-Path $bak4 'ARCADE-MODE.json') '{"mode":"everything"}'
    Run 'Start-ArcadeChange.ps1' $tryOut
    Check 'a damaged mode file means Look only' ($code -eq 1 -and (Has 'could not be read'))
    $script:out = ('x' | & $engine -NoProfile -File (Join-Path $scripts 'Set-ArcadeMode.ps1') 2>&1 | Out-String); $script:code = $LASTEXITCODE
    Check 'setup refuses to be answered by a program' ($code -eq 1 -and (Has 'owner has to answer'))

    '-- guided setup'
    function Answer([string[]]$Lines) {
        $script:queue = New-Object Collections.Queue; foreach ($l in $Lines) { $script:queue.Enqueue($l) }
        $script:out = ''
        try { [void](Invoke-ArcadeSetup { param($q) if ($script:queue.Count) { $script:queue.Dequeue() } else { '' } } 6>$null) }
        catch { $script:out = $_.Exception.Message }
    }
    $bak5 = Join-Path $root 'Backups5'
    Answer @('C D', $bak5, '1', 'no')
    Check 'setup saves nothing without YES' ((Has 'Nothing was saved') -and -not (Test-Path -LiteralPath $bak5))
    Answer @('C D', $bak5, '', 'YES')
    $m = Get-ArcadeMode $bak5
    Check 'pressing Enter chooses Look only' ($m.mode -eq 'look' -and ($m.originalDrives -join '') -eq 'CD')
    Answer @('nonsense', 'C', $bak5, '9', '2', (Join-Path $root 'missing'), "$emu|$data", 'YES')
    $m = Get-ArcadeMode $bak5
    Check 'wrong answers are asked again, and folders are saved' ($m.mode -eq 'folders' -and @($m.folders).Count -eq 2)
    Answer @('C', $bak5, '3', '', 'YES')
    $m = Get-ArcadeMode $bak5
    Check 'Full PC ends by itself unless the owner says otherwise' ($m.mode -eq 'full' -and $m.until)
    Answer @('C', $bak5, '3', '2', 'YES')
    $m = Get-ArcadeMode $bak5
    Check 'an owner can keep Full PC on' ($m.mode -eq 'full' -and -not $m.until)
    Answer @('', '', '', '', '')
    Check 'setup gives up after several empty answers' ((Has 'without changing anything') -and (Get-ArcadeMode $bak5).mode -eq 'full')
    if ($env:SystemRoot) {
        $refused = 0
        foreach ($f in $env:SystemRoot, ($env:SystemDrive + '\'), $env:ProgramFiles) { try { Assert-FolderChoice $f @() } catch { $refused++ } }
        Check 'folders that hold Windows cannot be chosen' ($refused -eq 3)
    }

    '-- devices'
    Import-Module (Join-Path $scripts 'ArcadeKit.psm1') -Force
    $was = @([pscustomobject]@{ name = 'Stick'; id = 'HID\VID_1&PID_1\7&aa' }, [pscustomobject]@{ name = 'Gun'; id = 'HID\VID_2&PID_2\7&bb' })
    $now = @([pscustomobject]@{ name = 'Stick'; id = 'HID\VID_1&PID_1\7&cc' }, [pscustomobject]@{ name = 'Pad'; id = 'HID\VID_3&PID_3\7&dd' })
    $script:out = @(Compare-ArcadeDevice $was $now) -join "`n"
    Check 'moved, missing and new devices are told apart' ((Has 'new ID .*Stick') -and (Has 'no longer connected: Gun') -and (Has 'newly connected: Pad'))
    Check 'the same devices show no change' (@(Compare-ArcadeDevice $was $was).Count -eq 0)
    Check 'an empty list is handled' (@(Compare-ArcadeDevice $was @()).Count -eq 2)
    if ($env:OS -eq 'Windows_NT') {
        Run 'Get-ArcadeDevice.ps1' @('-BackupRoot', $bak, '-Save')
        Run 'Get-ArcadeDevice.ps1' @('-BackupRoot', $bak)
        Check 'the device list is saved and compared' ($code -eq 0 -and (Has 'no difference'))
        $script:out
    }

    '-- report'
    Run 'Get-ArcadeReport.ps1' @('-LaunchBox', $lb, '-BackupRoot', $bak)
    Check 'the report runs to the end' ($code -eq 0 -and (Has '4 files checked, 0 damaged') -and (Has 'backup\(s\) of LaunchBox data'))
    if ($env:OS -eq 'Windows_NT') { $script:out }
}
finally {
    if (Test-Path -LiteralPath (Join-Path $plain 'link')) { (Get-Item -LiteralPath (Join-Path $plain 'link') -Force).Delete() }
    foreach ($folder in $root, $plain) {
        if (Test-Path -LiteralPath $folder) { Remove-Item -LiteralPath $folder -Recurse -Force }
    }
}
''
"$passed passed, $failed failed"
if ($failed) { exit 1 }
