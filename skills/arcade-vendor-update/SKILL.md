---
name: arcade-vendor-update
description: Install an update, patch, expansion drive or replacement drive from the arcade's maker, or a LaunchBox or emulator update, without losing the owner's own buttons, lights, playlists, scores, scripts and settings. Use before a vendor update such as an EHA Omega patch, and after one that wiped personal changes.
license: MIT
---
# Vendor updates that keep your setup

Load `arcade-safety` first. If it isn't available, stay read-only and tell the owner.

An update knows the machine as the maker shipped it. It doesn't know what the owner changed. The plan is: **list what is theirs, save it, let the update finish, then put back only what it undid.**

If the update has already run, start at [After](#after).

## Before

### 1. List what the owner changed

Keep the list in the owner's backup folder as `MY-SETUP.md`. For each item, write what it is, where it lives, why they want it, and how to put it back. Start with `Get-ArcadeChangeStatus.ps1`, which shows every change made with this toolkit. Then read the audit log and `ARCADE-NOTES.md`. If a lot was changed before the toolkit came along, use `arcade-audit` to estimate it and have the owner confirm. Ask about the rest:

| Personal change | Often lives in |
|---|---|
| Buttons for a game | Emulator `cfg` or `ctrlr` files, TeknoParrot profiles |
| Button lights | LEDBlinky's folder |
| Playlists, favorites and their order on the wheel | `LaunchBox\Data` |
| Extra steps for one game, custom launch commands | `LaunchBox\Data\Platforms`, `Emulators.xml` |
| Menu options, screen choice, themes | `LaunchBox\Data`, `LaunchBox\Themes` |
| Startup and marquee videos, artwork | LaunchBox and the maker's own folders |
| Startup shortcuts, scheduled tasks, helper scripts | Windows |
| Windows settings, such as screens, sound or video types | Windows. No file backup covers these, so write them down |
| Games and emulators the owner added | Ideally the owner's own drive |
| High scores and saves | See `arcade-high-scores` |

### 2. Learn what the update does

Read the maker's instructions for this exact update. If they don't answer these, the owner should ask the maker:

- Does it add files, replace files, or replace a whole drive?
- Does it replace LaunchBox's `Data` folder or any emulator folder?
- Which version must the machine be on? Can it be reversed?
- Can settings saved by the old version be loaded into the new one?
- Does it need certain drive letters? **A new expansion drive can clash with the letter of a drive the owner added.** Sort that out with the maker first.

Don't guess the answers. If nobody knows, plan as if everything will be replaced.

### 3. Save everything

1. Make fresh backups of layers 1 and 2 with `arcade-backup`, and of high scores. Note the folder names. You compare against them later.
2. Copy anything on the list that those don't cover, such as themes, startup videos, shortcuts and scheduled tasks.
3. Use the maker's own backup too. On EHA, that is **Omega Settings > Backup Omega Content**. EHA says it covers LaunchBox and Big Box settings, Gun4IR and LEDBlinky settings, favorites, MAME settings and high scores, and startup and marquee videos. It doesn't mention other emulators, playlists, scripts or Windows settings, so don't count on it for those.
4. Have a full image of the Windows drive before any update that touches it. If there isn't one, say what that risks and recommend waiting.
5. Check that the owner has their license files somewhere safe.
6. If a whole drive is being replaced, the old one is the best backup there is. Keep it, labeled and unchanged, for a few months. If the maker wants it sent in, make the backups first and check that they open.

### 4. Agree on the plan

Tell the owner what the update brings, what it may undo, how you'll put it back, how long to allow, and the way back if it fails. Wait for a yes. Don't start just before guests arrive.

## During

- The owner follows the maker's steps, in the maker's order. Don't skip, combine or "improve" them.
- Close Big Box, LaunchBox and the emulators. Don't interrupt the update or cut the power.
- If it stops with an error, take a photo and contact the maker. Don't force it through.
- Make no personal changes until it has finished and been tested.

## After

1. **Test it as delivered first.** Restart, then check the menu, the screens, the sound, the controls and a few games. If something is broken now, it is the update's problem, and the maker can help. Once personal changes are back, nobody can tell.
2. **Back up the new state** with `Backup-LaunchBoxData.ps1`. This is the new clean starting point. Keep the old backups. Their folder names show which is which.
3. **See what was undone:**
   - `Get-ArcadeChangeStatus.ps1` shows which tracked changes are lost.
   - `Compare-ArcadeBackup.ps1 -Backup "<backup from before>"` lists files that are different, gone or new. Run it for LaunchBox and again for settings.
   - Go through `MY-SETUP.md` for everything else, Windows settings above all.
4. **Decide item by item with the owner:**

   | What you find | What to do |
   |---|---|
   | Still works | Leave it |
   | The update now does the same thing | Keep the maker's version, and retire the old change |
   | Undone, and the file is otherwise the same | Put it back |
   | Undone, and the update also changed that file | Make the owner's edit again in the **new** file |
   | Not sure | Leave the maker's version, and ask |

5. **Put things back one at a time**, each as a tracked change, and test each one. Start with what the owner misses most.
6. Log the update with `Add-ArcadeLogEntry.ps1 -Kind maker-update`, update `MY-SETUP.md`, make a last backup, and save a new starting point with `Save-ArcadeBaseline.ps1`.

### Don't restore the old folder over the new one

It is the tempting shortcut, and it can remove the new games and fixes the update just brought. An old LaunchBox `Data` folder doesn't know about games added since. The same care applies to **Import Omega Backup**: EHA's page doesn't say how it behaves after an update, so ask EHA before using it on a newer version.

If the update has to be abandoned, that is different. Go back completely, using the image or the old drive, and don't mix old and new.

## LaunchBox and emulator updates

- **LaunchBox** says updates should leave data files alone, and keeps past installers in `LaunchBox\Updates`. Choose the folder **above** LaunchBox in the installer, or you get a second copy inside the first. [LaunchBox's page](https://feedback.launchbox-app.com/help/articles/8637029-installing-updating-and-managing-launchbox)
- **Emulators managed by LaunchBox:** update one at a time and avoid **Update All**. For RetroArch, **Reinstall** removes the whole folder, settings and customizations included. [LaunchBox's page](https://feedback.launchbox-app.com/help/articles/4887811-updating-emulators-and-retroarch-cores-without-breaking-launchbox)
- An emulator the maker set up is part of their build. Ask whether they support updating it.

For choosing whether to update at all, see `arcade-upgrade`.

## Seen in practice

One owner copied their LaunchBox data before adding an expansion drive. The upgrade didn't need it. A year later, when a crash blanked the menu files, that copy was the newest good one and brought the arcade back.

That shows the worth of the backup, not of this whole routine. The steps here come from the makers' documentation and careful practice, and haven't yet been followed through a real vendor update.
