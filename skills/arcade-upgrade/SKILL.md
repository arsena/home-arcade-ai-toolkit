---
name: arcade-upgrade
description: Plan and carry out careful upgrades to a home arcade PC, such as graphics drivers, LaunchBox or emulator updates, new controllers, light guns, bigger drives or expansion packs, with a way back at each stage. Use before the owner updates, installs, adds or replaces anything.
license: MIT
---
# Upgrades

Load `arcade-safety` first. If it isn't available, stay read-only and tell the owner.

A working arcade doesn't need the newest version of everything. First ask what the owner wants to gain. If the answer is nothing, recommend leaving it.

## Plan

1. Write down the present versions and hardware, from `Get-ArcadeReport.ps1`.
2. Read the maker's current instructions for this machine and the release notes for the update. Look them up now, because old advice goes stale.
3. Check the warranty before anything inside the cabinet.
4. Choose the way back **before** you begin. Can you return to the old version? Where is its installer?
5. Bring the backups up to date with `arcade-backup`. A driver, Windows or drive change needs layer 3, the full image of the Windows drive. If there isn't one, say so and recommend waiting.
6. Give the owner the plan: gain, risk, time, way back. Wait for a yes.

## By type

- **Graphics driver:** use the hardware maker's site, and note the present version first. EHA says to install the Game Ready driver without GeForce Experience.
- **LaunchBox and Big Box:** back up layer 1 first. Themes and add-ons can break after a major version.
- **Emulators:** put the new version in a new folder beside the old one, and test with a few games. Game sets are tied to emulator versions, so MAME updates often stop games from working.
- **Windows updates:** EHA ships with them off. Turning them on is the owner's decision, with an image first.
- **Controllers and light guns:** add one device at a time. Adding one can change the player order, so record it before.
- **Drives:** the owner does the hardware work with the PC off and unplugged, after taking photos of every cable. Never change a drive letter that games depend on. Identify drives by name and size, never by position in a list.

## Afterward

Test the menu, the sound, both screens, each player's controls, and one game per emulator. Keep the old version and the backups for a few weeks. Write the new versions in the notes.
