---
name: arcade-wont-start
description: Repair LaunchBox or Big Box when it will not open or reports a corrupt, invalid or missing XML file, such as "Settings.xml", "hexadecimal value 0x00" or "root element is missing". Use when the arcade menu fails to load, often after a freeze or power cut.
license: MIT
---
# The arcade menu won't start

Load `arcade-safety` first. If it isn't available, stay read-only and tell the owner.

Tell the owner early that this error is about menu files, and that nothing so far points to lost games. Ask them not to reset, reinstall or run a disk repair.

1. **Get a photo of the error.** Note the file it names.
2. **Reach the desktop.** Click OK on the error. If there is no desktop, press Windows+R, type `explorer` and press Enter.
3. **Check every file, not just the named one.** Run `Test-LaunchBoxData.ps1`. LaunchBox reports only the first bad file it meets.
4. **Save the damaged state.** Run `Backup-LaunchBoxData.ps1 -Evidence`.
5. **Look for the cause before repairing.** Run `Get-ArcadeReport.ps1`. If the PC is crashing, a crash mid-repair can blank the files again. See `arcade-crashes`. If a drive shows errors, back up first.
6. **Find good copies, newest first:**
   - this toolkit's backups
   - `LaunchBox\Backups`, where LaunchBox keeps its own `.7z` files
   - dated folders left by the maker or the owner

   Extract an archive to a new folder on the owner's backup drive, never over `Data`. Check it with `Test-LaunchBoxData.ps1 -DataFolder`. The newest backup may hold the same damage.
7. **Show the plan.** Run `Restore-LaunchBoxData.ps1 -From "<good copy>"` without `-Apply`. Tell the owner the date of each copy, and that later changes to those settings may need redoing.
8. **Close Big Box and LaunchBox, with the owner's yes.** They can overwrite files as they exit. Wait 30 seconds.
9. **Restore** with `-Apply`.
10. **Test with the owner:** the menu opens on the right screen, the controls work, a game starts, and it still works after a restart.
11. Make a fresh backup, then deal with the cause.

If there is no good copy, stop. Don't build a settings file by hand. Ask the maker, or LaunchBox support, before going further.

## Seen in practice

The error named `Settings.xml`. Four files were filled with zero bytes: `Settings.xml`, `GameControllers.xml`, `InputBindings.xml` and `ListCache.xml`. A blue screen had hit two seconds after LaunchBox saved them. The first good backup found was about 17 months old, but a wider search turned up copies five months newer. Restoring only those four brought the machine back. Afterward the menu opened on the wrong screen, so check the screens too.
