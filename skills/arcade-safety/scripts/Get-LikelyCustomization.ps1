<#
.SYNOPSIS
  READ ONLY for the arcade. Estimates what has changed since the arcade came from its maker.
.DESCRIPTION
  For owners who never saved a starting point. It works from dates and, if there is one, an old copy
  of LaunchBox's data. Every finding is a lead to ask the owner about, not a fact.
  With -Save it writes the list to the backup folder.
.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File Get-LikelyCustomization.ps1 -LaunchBox "C:\LaunchBox" -Folder "D:\MAME" -DeliveredOn 2026-01-31 -BackupRoot "P:\Arcade-Backups" -Save
#>
param(
    [string]$LaunchBox,
    [string[]]$Folder,
    # The day the arcade arrived, as yyyy-MM-dd. Leave it out to see dates that may help the owner remember.
    [string]$DeliveredOn,
    # An extracted copy of LaunchBox's Data folder from around delivery.
    [string]$OldData,
    [string]$BackupRoot = $env:ARCADE_BACKUP_ROOT,
    [switch]$Save,
    [int]$Show = 30
)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'ArcadeKit.psm1') -Force
try {
    $LaunchBox = Resolve-LaunchBox $LaunchBox
    if ($Save) { $BackupRoot = Resolve-BackupRoot $BackupRoot $LaunchBox }
    $files = @(Get-AuditFile $LaunchBox $Folder -NoHash)
    $installed = $null
    if ($env:SystemRoot) { $installed = (Get-CimInstance Win32_OperatingSystem).InstallDate }

    if (-not $DeliveredOn) {
        Write-Output 'When did the arcade arrive? Ask the owner, or look at the order or shipping email.'
        if ($installed) { Write-Output "Windows was installed or last upgraded on $($installed.ToString('yyyy-MM-dd'))." }
        Write-Output 'Days when the most files appeared:'
        $files | Group-Object { $_.created.Substring(0, 10) } | Sort-Object Count -Descending | Select-Object -First 8 | ForEach-Object { Write-Output "  $($_.Name): $($_.Count) files" }
        Write-Output 'A big early group is often the maker building or copying the machine. Run this again with -DeliveredOn.'
        exit 0
    }
    $delivered = [datetime]::MinValue
    if (-not [datetime]::TryParseExact($DeliveredOn, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::None, [ref]$delivered)) {
        throw 'Write the date as yyyy-MM-dd, for example 2026-01-31.'
    }
    if ($delivered -gt (Get-Date)) { throw 'That date is in the future.' }

    $findings = @()
    if ($OldData) {
        Assert-FullPath $OldData
        if (-not (Test-Path -LiteralPath (Join-Path $OldData 'Settings.xml'))) { throw "This is not a copy of LaunchBox's Data folder, because it has no Settings.xml: $OldData" }
        $data = Join-Path $LaunchBox 'Data'
        $lists = foreach ($top in $OldData, $data) {
            , @(Get-ChildItem -LiteralPath $top -Recurse -File -Force | ForEach-Object {
                    [pscustomobject]@{ key = $_.FullName.Substring($top.TrimEnd('\', '/').Length).TrimStart('\', '/'); value = (Get-Sha256 $_.FullName) } })
        }
        foreach ($d in @(Compare-KeyedList $lists[0] $lists[1])) {
            $sure = 'strong'; $why = 'It differs from the old copy'
            if ($d.change -eq 'different' -and (Test-ChangesByItself (Join-Path $data $d.key))) { $sure = 'weak'; $why += ', but this kind of file is also rewritten in normal use' }
            $findings += [pscustomobject]@{ sure = $sure; kind = 'compared'; date = ''; what = "LaunchBox data file is $($d.change) compared with the old copy"; why = $why; where = (Join-Path $data $d.key) }
        }
        # The comparison is better evidence than dates, so dates are used only for other folders.
        $files = @($files | Where-Object { -not (Test-IsInside $_.key $data) })
    }
    $findings += @(Get-FileEvidence $files $delivered)
    $windows = Get-WindowsState
    foreach ($part in 'programs', 'startup', 'tasks', 'drives') {
        $findings += @(Get-DatedEvidence @(Get-PropertyOrNull $windows.parts $part) $part $delivered)
    }

    Write-Output "Possible changes since $DeliveredOn. These are leads, not facts, and they don't show who made the change."
    if ($installed -and $installed.Date -gt $delivered) {
        Write-Output "WARNING: Windows was installed or upgraded on $($installed.ToString('yyyy-MM-dd')), after delivery. If the drive was replaced or copied then, the dates mean little here."
    }
    $limit = $delivered.AddDays(1).ToString('yyyy-MM-dd')
    $newer = @($files | Where-Object { $_.created -ge $limit }).Count
    if ($files.Count -gt 20 -and $newer / $files.Count -gt 0.8) {
        Write-Output "WARNING: $newer of $($files.Count) files have a creation date after delivery. The folders were probably copied, so dates mean little here."
    }
    foreach ($sure in 'strong', 'medium', 'weak') {
        $set = @($findings | Where-Object { $_.sure -eq $sure } | Sort-Object date, where)
        Write-Output ''
        Write-Output "Evidence is ${sure}: $($set.Count)"
        foreach ($group in @($set | Group-Object what, why)) {
            Write-Output "  $($group.Group[0].what): $($group.Count). $($group.Group[0].why)."
            foreach ($f in @($group.Group | Select-Object -First $Show)) {
                $detail = Get-PropertyOrNull $f 'detail'
                if ($detail) { $detail = "  ($detail)" }
                Write-Output "    $($f.date) $($f.where)$detail"
            }
            if ($group.Count -gt $Show) { Write-Output "    ...and $($group.Count - $Show) more. Use -Show or -Save to see them all." }
        }
    }
    Write-Output ''
    foreach ($problem in @($windows.notChecked)) { Write-Output "NOT CHECKED: $problem" }
    $startup = @(Get-PropertyOrNull $windows.parts 'startup' | Where-Object { $_ -and -not $_.date })
    if ($startup.Count) { Write-Output "$($startup.Count) startup item(s) carry no date. Ask the owner about: $(@($startup | ForEach-Object { $_.key.Split('\')[-1] }) -join ', ')" }
    Write-Output 'NOT CHECKED: most Windows settings, the button board, drivers, artwork, themes and games.'

    if ($Save) {
        $target = Get-AuditFolder $BackupRoot
        if (-not (Test-Path -LiteralPath $target)) { New-Item -ItemType Directory -Path $target -Force | Out-Null }
        $path = Join-Path $target ('since-delivery_' + (Get-Date -Format 'yyyy-MM-dd_HHmmss') + '.csv')
        $findings | Select-Object sure, kind, date, what, why, where, detail, @{ n = 'owner says'; e = { '' } } | Export-Csv -LiteralPath $path -NoTypeInformation -Encoding UTF8
        Write-Output "Saved the full list: $path"
    }
    Write-Output 'Nothing on the arcade was changed.'
    exit 0
}
catch { Write-Output "STOPPED: $($_.Exception.Message)"; exit 1 }
