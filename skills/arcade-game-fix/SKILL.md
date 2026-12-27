---
name: arcade-game-fix
description: Troubleshoot one game that will not start, crashes, shows a black screen, has no sound or skips its video on a home arcade PC while other games work. Covers MAME, RetroArch, TeknoParrot and PC games launched from LaunchBox or Big Box.
license: MIT
---
# One game doesn't work

Load `arcade-safety` first. If it isn't available, stay read-only and tell the owner.

## Narrow it down

1. **Which copy?** Get the platform and the exact menu entry. There may be several.
2. **Did it ever work?** If so, what changed: a drive, an update, new hardware, a moved folder?
3. **Is it only this one?** Try another game on the same emulator, and another from the same drive.
4. **Start it straight from its emulator.** Ask first, because it takes over the screen. If it works there, the problem is in how LaunchBox starts it. If not, LaunchBox isn't to blame.
5. **Read the logs and the launch path.** A path to a drive letter that isn't connected explains many "dead" games.

## Usual suspects

| Symptom | Check |
|---|---|
| Nothing happens | Missing drive, moved file, wrong emulator chosen |
| Black screen after loading | Intro video that can't play, wrong screen, missing Windows component |
| Error about missing files | Emulator and game set are from different versions |
| Starts, then closes | Missing light gun or wheel, first-run question hidden behind the menu |
| Works, but on the marquee | `arcade-screens` |

Look up the exact error text and version before you suggest a fix. Prefer the emulator's own documentation.

## Fix it

- Change this game only. Don't update the emulator to fix one game, because an update can break others. If an update really is needed, use `arcade-upgrade`.
- Don't replace game files. If one is missing or damaged, tell the owner, and send them to the maker or to their own copy.
- If the fix needs something new, put it on the owner's drive when that works, and never inside another game's folder.
- Windows components such as codecs are shared. Say which other games could be affected.
- Test from Big Box, twice.

## Seen in practice

A light gun game went black after loading. Windows was sending its videos to a codec pack that had been installed inside *another* game's folder, and that folder was gone. A setting for that one video type, which can be undone, fixed the black screen in two test runs. About 50 other file types still pointed to the missing folder. The owner was told, and they were left alone because nothing else was known to be broken.
