<#
.SYNOPSIS
  Copies small settings files from emulator and lighting folders to a dated, checked backup.
.DESCRIPTION
  Reads the folders you list and writes only to the backup folder. Skips games and
  other big files. Score files often have no extension, so use -AllTypes for those folders.
.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File Backup-ArcadeSettings.ps1 -Folder "D:\Emulators\MAME|C:\LEDBlinky" -BackupRoot "P:\Arcade-Backups"
#>
param(
    # Full paths, separated by |
    [Parameter(Mandatory = $true)][string[]]$Folder,
    [string]$BackupRoot = $env:ARCADE_BACKUP_ROOT,
    [string]$Extension = '.ini|.cfg|.xml|.json|.opt|.conf|.config|.lay|.ipc|.hi|.nv|.srm|.sav',
    # Copy every file type. Use it for score and save folders only, such as MAME's nvram,
    # where many files have no extension.
    [switch]$AllTypes,
    [int]$MaxFileMB = 5,
    [int]$Keep = 5
)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'ArcadeKit.psm1') -Force
try {
    $BackupRoot = Resolve-BackupRoot $BackupRoot
    $wanted = @(Split-PathList $Extension)
    $number = 0
    $sources = @(Split-PathList $Folder)
    $items = @(foreach ($source in $sources) {
            Assert-FullPath $source
            $source = [IO.Path]::GetFullPath($source).TrimEnd('\', '/')
            if (-not (Test-Path -LiteralPath $source -PathType Container)) { throw "Folder not found: $source" }
            if ([IO.Path]::GetPathRoot($source).TrimEnd('\', '/') -eq $source) { throw "Give an emulator's own folder, not a whole drive: $source" }
            if (Test-IsInside $BackupRoot $source) { throw "The backup folder is inside $source, so it would copy itself." }
            $number++
            # The number keeps two folders with the same name apart.
            $label = '{0:D2}_{1}' -f $number, [IO.Path]::GetFileName($source)
            foreach ($file in Get-ChildItem -LiteralPath $source -Recurse -File) {
                if (-not $AllTypes -and $wanted -notcontains $file.Extension) { continue }
                if ($file.Length -gt ($MaxFileMB * 1MB)) { continue }
                [pscustomobject]@{
                    FullName = $file.FullName; Length = $file.Length
                    Relative = Join-Path $label $file.FullName.Substring($source.Length).TrimStart('\', '/')
                }
            }
        })
    # Each set of folders has its own history, so one set never pushes out another.
    $sha = [Security.Cryptography.SHA256]::Create()
    $key = [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes((($sources | ForEach-Object { $_.ToLowerInvariant() }) -join '|') + $AllTypes))).Replace('-', '').Substring(0, 8)
    $result = New-VerifiedBackup $items (Join-Path $BackupRoot 'Settings') "Settings-$key" $Keep
    [IO.File]::WriteAllText((Join-Path $result.Folder 'WHERE-THESE-CAME-FROM.txt'),
        ((@(for ($i = 0; $i -lt $sources.Count; $i++) { '{0:D2} = {1}' -f ($i + 1), $sources[$i] }) -join "`r`n") + "`r`n"))
    Write-Output "Backed up and checked $($result.Count) settings files ($([Math]::Round($result.Bytes / 1MB, 1)) MB): $($result.Folder)"
    if ($result.Removed) { Write-Output "Removed $($result.Removed) older backup(s) of the same folders." }
    if ($result.Shrunk) { Write-Output 'WARNING: this backup is less than half the size of the last one. No old backups were removed. Find out why before trusting it.' }
    foreach ($source in $sources) {
        $warning = Get-SameDiskWarning $source $BackupRoot
        if ($warning) { Write-Output "WARNING ($source): $warning" }
    }
    exit 0
}
catch { Write-Output "STOPPED: $($_.Exception.Message)"; exit 1 }
