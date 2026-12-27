---
name: arcade-backup
description: Plan, make, check and restore backups of a home arcade PC, including LaunchBox data, emulator settings, high scores, the Windows drive and large game drives. Use when the owner asks about backups, before any upgrade or repair, or when no recent backup exists.
license: MIT
---
# Arcade backup

Load `arcade-safety` first. If it isn't available, stay read-only and tell the owner.

## Four layers

Most owners have none of these, or only the first. Show the owner which ones they have, and be clear about what each does not cover.

| Layer | Covers | How | How often |
|---|---|---|---|
| 1. Menu data | Playlists, game list, menu settings | `Backup-LaunchBoxData.ps1` | Daily or weekly, and before changes |
| 2. Settings and scores | Emulator controls, high scores, button lights | `Backup-ArcadeSettings.ps1`, plus the maker's own tool | Monthly, and before changes |
| 3. Windows drive | The whole startup drive, so a dead drive can be replaced | A disk image to an external drive, made by the owner | Yearly, and before upgrades |
| 4. Games | Game drives | A second drive, or the maker's replacement service | Once, then after additions |

Only layers 3 and 4 help if a drive dies. If a layer is missing, say what the owner would lose.

## Layer 1

1. Run `Backup-LaunchBoxData.ps1`. It refuses to save damaged data as a good backup. If that happens, go to `arcade-wont-start`.
2. Report the file count and folder. Pass on every `WARNING`, above all the one about the same physical disk.
3. To make it automatic, offer a Windows scheduled task. Explain it, get a yes, write down how to remove it, and check the next day that it ran.

## Layer 2

1. Find the emulators this machine really uses. Don't assume. Look at `LaunchBox\Data\Emulators.xml`, read-only.
2. Run `Backup-ArcadeSettings.ps1` with those folders, separated by `|`. Add the lighting folder.
3. For high scores, make a second run on the score folders with `-AllTypes`, because many score files have no extension. See `arcade-high-scores`.
4. It copies files up to 5 MB, and without `-AllTypes` only common settings types. Tell the owner that anything else, such as large save files and memory cards, is not included.
5. On an EHA machine, also ask the owner to run **Backup Omega Content** in LaunchBox.

## Layer 3

Don't run imaging yourself. Look up a current, well-regarded imaging tool on its official site and walk the owner through it. The dangerous moment is choosing drives: source and destination are easy to swap. Have them read both names and sizes aloud before they start, and unplug other external drives. Make the tool's rescue USB stick, and check that the PC can start from it.

## Layer 4

Work out the total size first. These drives can be many terabytes, and a copy can take days. Ask the maker what a replacement drive costs before the owner buys one. Never use a mirror or sync option that deletes at the destination.

## Restoring

1. Save the present state first: `Backup-LaunchBoxData.ps1 -Evidence`.
2. Restore the fewest files that fix the problem. A full restore also throws away good recent changes.
3. For LaunchBox, use `Restore-LaunchBoxData.ps1`. Show the owner the plan before `-Apply`.
4. For settings, use `Start-ArcadeChange.ps1`, then copy back only the files needed. `WHERE-THESE-CAME-FROM.txt` in the backup lists the original folders.

## A backup you haven't tested is a hope

After the first backup, open a few of the copied files. Run `Test-LaunchBoxData.ps1 -DataFolder "<backup>\files"`. Say when the last test was.
