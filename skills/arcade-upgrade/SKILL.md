---
name: arcade-upgrade
description: Plan and carry out careful software upgrades on a home arcade PC, such as graphics drivers, Windows updates, new programs, and LaunchBox or emulator updates, with a way back at each stage. Use before the owner updates or installs software. New parts, new games and maker updates have their own skills.
license: MIT
---
# Software upgrades

Load `arcade-safety` first. If it isn't available, stay read-only and tell the owner.

For an update, patch or drive from the arcade's maker, use `arcade-vendor-update`. It also covers keeping the owner's own settings through any update.

A working arcade doesn't need the newest version of everything. First ask what the owner wants to gain. If the answer is nothing, recommend leaving it.

## Plan

1. Write down the present versions and hardware, from `Get-ArcadeReport.ps1`.
2. Read the maker's current instructions for this machine and the release notes for the update. Look them up now, because old advice goes stale.
3. Check the warranty before anything inside the cabinet.
4. Choose the way back **before** you begin. Can you return to the old version? Where is its installer?
5. Bring the backups up to date with `arcade-backup`. A driver, Windows or drive change needs layer 3, the full image of the Windows drive. If there isn't one, say so and recommend waiting.
6. Decide where each new file will go. Use the owner's own drive whenever it can work, as `arcade-safety` explains. If an installer picks the Windows drive, look for its option to change that.
7. Give the owner the plan: gain, risk, time, what goes on which drive, way back. Wait for a yes.

## By type

- **Graphics driver:** use the hardware maker's site, and note the present version first. EHA says to install the Game Ready driver without GeForce Experience.
- **LaunchBox and Big Box:** back up layer 1 first. Themes and add-ons can break after a major version. Past installers are kept in `LaunchBox\Updates`.
- **Emulators:** put the new version in its own folder on the owner's drive, leave the original where it is, and test with a few games. Game sets are tied to emulator versions, so MAME updates often stop games from working.
- **Windows updates:** EHA ships with them off. Turning them on is the owner's decision, with an image first.
- **New games:** use `arcade-new-games`.
- **Programs and tools:** ask if one is really needed. Prefer a version that runs from its own folder on the owner's drive.
- **New parts, such as drives, memory, controllers and screens:** use `arcade-hardware`.

## Afterward

Test the menu, the sound, both screens, each player's controls, and one game per emulator. Keep the old version and the backups for a few weeks. Write the new versions in the notes.
