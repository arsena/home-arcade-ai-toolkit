# Extreme Home Arcades (EHA) Omega systems

Unofficial notes from EHA's public wiki, plus what was seen on one pedestal. Machines differ, so check each point on the machine in front of you.

## How it is put together

- Windows 10, with Big Box as the arcade menu and LaunchBox as its desktop editor. EHA describes two drives: a small **Omega boot drive** (Windows) and a large **Omega hard drive** (games). [Installation guide](https://www.extremehomearcades.com/wiki/omega-drive-installation-guide)
- Expansion drives may add many more drive letters. Two letters can be one physical disk, so check before you call one a backup of the other.
- LaunchBox is under the Windows user folder in EHA's own instructions (`Administrator/LaunchBox`). It may be elsewhere on yours.
- Treat the Omega drives and any EHA expansion drives as original. New things go on a drive the owner added.
- Game drives are often almost full. That can be normal.
- Button boards are often I-PAC, set up with WinIPAC. LEDBlinky may run the button lights. Some games need TeknoParrot.

## EHA's own guidance to respect

- Don't change **Omega Settings** beyond the options the installation guide lists.
- Display: 1920 x 1080 at 100% scaling and 60 Hz for the main screen. The marquee uses its native size, commonly 1920 x 340.
- Install the NVIDIA Game Ready driver only. EHA says GeForce Experience interferes with arcade games.
- Windows updates come switched off on purpose. Don't turn them on without asking the owner.
- After leaving Big Box, wait 30 seconds before opening LaunchBox. EHA warns that rushing can corrupt files. [LaunchBox page](https://www.extremehomearcades.com/wiki/front-end-launchbox)
- License files belong to the owner. Never copy them into a shared place.

## EHA's own backup

In LaunchBox, **Tools > Omega Settings > Backup Omega Content** saves settings, favorites, MAME settings and high scores, and startup and marquee videos. **Import Omega Backup** restores it. Use this as well as the toolkit's backups. The owner runs it by hand. EHA's page doesn't say how an old backup behaves on a newer Omega version, so ask EHA first. For updates and expansion drives, use `arcade-vendor-update`.

## Getting to the desktop

- Hold Player 1 START (or SHIFT, on panels that have one), press Player 2 START repeatedly until the Big Box menu opens, then choose Exit. [Windows page](https://www.extremehomearcades.com/wiki/back-end-windows)
- AUX switch to the right makes the trackball a mouse. A real keyboard is still strongly recommended.
- If it is frozen, try in this order: Windows key, Alt+Tab, Ctrl+Alt+Del. Holding the power button is the last resort, because it can damage files.

## When to call EHA

Send the owner to EHA before work inside the cabinet, on a drive that is failing, on licenses, or on anything that may be under warranty. Contact details are on [their site](https://www.extremehomearcades.com/).
