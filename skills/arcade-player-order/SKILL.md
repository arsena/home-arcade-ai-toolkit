---
name: arcade-player-order
description: Record and fix which controller, joystick or light gun is player 1, 2, 3 or 4 on a home arcade PC. Use when players are swapped after a restart, a new controller takes over player 1, or JOYCODE numbers in MAME keep changing.
license: MIT
---
# Player order

Load `arcade-safety` first. If it isn't available, stay read-only and tell the owner.

## Why it changes

Windows and the emulators number devices as they find them. A restart, a different USB port or one extra controller can shift everyone. Panels that act as a **keyboard** don't have this problem, because each button always sends the same key. Check that first.

## Record it while it works

This is the most useful step, and it changes nothing on the arcade.

1. Run `Get-ArcadeDevice.ps1 -Save`.
2. Have the owner press a button on each controller, in the emulator's own input screen. Write in the notes which one is each player.
3. Put a small label on each USB plug and its port. Suggest leaving them there.

## When players are swapped

1. Ask what was plugged in, unplugged or restarted since it last worked.
2. Run `Get-ArcadeDevice.ps1` and read the comparison. A device "moved to another port" may only need its old port back. **Try that before any setting.**
3. Unplug extra controllers, restart, and test. If that fixes it, the extra one took a place.
4. Find out how far it goes: every game, one emulator or one game.

## Pin the order in MAME

MAME can tie a device's ID to a player number. See [Stable Controller IDs](https://docs.mamedev.org/advanced/devicemap.html).

1. Get the IDs from MAME: **Input Settings > Input Devices > Copy Device ID**, or the `Input: Adding` lines when MAME runs with `-verbose`. Use those, not the ones from Windows.
2. See if `mame.ini` already names a `ctrlr` file. If it does, that file holds this machine's layout. Edit it rather than replacing it.
3. Start a tracked change for the `ctrlr` file, and for `mame.ini` if it must change, with MAME closed.
4. Inside the file's `<input>` element add one line per device, and write `&` as `&amp;`:

   ```xml
   <mapdevice device="part of the device ID" controller="JOYCODE_1" />
   <mapdevice device="part of the other ID" controller="JOYCODE_2" />
   ```

   Light guns use `GUNCODE_1`. Some act as mice and use `MOUSECODE_1`.
5. `mapdevice` works only in the `ctrlr` file. MAME ignores it in `default.cfg` and in a game's own file.

**Limits:** two devices of the same model may have IDs too alike to tell apart. If one is missing when MAME starts, the rest may not get the numbers you expect. If LEDBlinky reads the MAME controls, check the lights afterward.

## Other emulators

Each has its own rule. Read its current documentation, and look for a setting that picks a device by name rather than by number. Don't install a tool that replaces a system DLL without the owner's clear yes.

## Test

Shut down fully, start again and check each player in two games. Do it twice. One good restart isn't proof, because the order can be right by chance.

This skill is built from documentation and owners' reports. It hasn't been tried on a real machine yet.
