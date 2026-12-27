---
name: arcade-hardware
description: Plan and set up hardware upgrades for a home arcade PC, such as an extra drive, SSD, memory, graphics card, controllers, wireless adapter, light guns, new screen or dynamic marquee. Use before the owner buys or fits a part, or when new hardware isn't working.
license: MIT
---
# Hardware upgrades

Load `arcade-safety` first. If it isn't available, stay read-only and tell the owner.

You do the homework, the checks and the settings. **The owner, or a professional, does everything inside the cabinet.** Sending the owner to the maker is a good result, not a failure.

## 1. Before anyone buys

1. **What should get better?** "It feels slow" and "more games" need different parts. Find the real limit first. A new part won't fix a wrong setting.
2. **Learn what is there.** Run `Get-ArcadeReport.ps1`: motherboard, memory and slots, graphics card, drives. It can't see the power supply, the space, the free cables or the airflow. The owner has to read the label and take photos, with the power off.
3. **Ask the maker** about this exact machine: does this part fit, does fitting it affect the warranty, and do they sell or fit it? EHA says its older machines used different parts and that owners should [call to see what fits](https://www.extremehomearcades.com/wiki/computer-upgrades). It advertises one year on electronic parts and a lifetime on hands-on parts. What owner changes do to that isn't stated there, so ask.
4. **Check the fit** in the table below, against the part's own specification page. Look it up now. Don't rely on memory.
5. **Tell the owner:** the gain, total cost, what could go wrong, whether it can be reversed, and what you could not confirm. Never say "it will fit" when a measurement is missing.

| Upgrade | Check before buying |
|---|---|
| **Extra drive** | Free port and power cable, or a USB port that stays free. Room, mounting and heat. A free letter |
| **SSD for Windows** | The right type and slot. How the maker wants the startup drive replaced |
| **Memory** | Type, speed, free slots, the most the board takes. Match the set that is there |
| **Graphics card** | Length and height in the cabinet, power supply size and plugs, airflow, enough outputs for every screen |
| **Controllers** | Works with the emulators in use. How it connects, and how many at once |
| **Wireless adapter** | The exact model number, a current driver for this Windows, a clear path to the players |
| **Light guns** | The type, room for sensors, distance from the screen. A marquee on the machine can get in the way, EHA warns. See `arcade-light-guns` |
| **Main screen** | 1920 x 1080 at 60 Hz on an EHA machine, low delay in game mode, the inputs, the weight on the mount |
| **Dynamic marquee** | A free output on the graphics card, power, mounting, its native size, and what draws the pictures |

## 2. Before fitting

1. **Backups.** Layers 1 and 2 from `arcade-backup` for any upgrade. For work inside the PC, add a full image of the Windows drive.
2. **Save a starting point** with `Save-ArcadeBaseline.ps1`, and the device list with `Get-ArcadeDevice.ps1 -Save`. They show later what moved.
3. **Write down** the drive letters, the screen layout, the player order and the present driver versions.
4. Have the new part's driver ready from its maker's site, for that exact model. Keep the old driver's installer too.
5. **One upgrade at a time.** If two parts go in together and something breaks, nobody knows which one did it.

## 3. Fitting: the owner's part

Give the owner these steps, in this order:

1. Shut down from the Start menu. Never pull the plug on a running arcade.
2. Unplug it at the wall. Press the power button once to drain what is left.
3. Take photos of every cable before touching one.
4. Touch bare metal on the case first, and hold parts by the edges.
5. Don't force anything. If it doesn't slide in, stop.
6. Keep the old part, labeled. It is the way back.
7. Leave the power supply closed, and never touch a screen's insides. Those jobs are for a professional.
8. Check that no cable touches a fan and that the vents are clear. Then start it with the panel still open enough to see.

If there is smoke, a burning smell or a loud noise, unplug it at the wall and stop.

## 4. After fitting

1. **Look before you set anything.** Does the arcade start? Does Windows see the part? Run `Compare-ArcadeBaseline.ps1` and `Get-ArcadeReport.ps1`.
2. **Every old drive still has its old letter.** If one moved, don't start Big Box. LaunchBox can save paths that no longer exist. Go to "Drives" below.
3. Install the driver if one is needed, with the owner's yes. That needs Full PC mode.
4. Test the menu, both screens, the sound, each player, and one game for each emulator. Then use the new part for an hour, and check for heat and new errors.
5. Log it with `Add-ArcadeLogEntry.ps1 -Kind drive` or `-Kind note`, with the way back. Update `MY-SETUP.md`, and save a new starting point.
6. Keep the old part for a few months.

### Drives

- A new drive has to be prepared in Windows **Disk Management, by the owner**. This wipes the drive you choose, so it is the most dangerous minute of the job. Have the owner read out the size and name, check it is the empty new one, and only then go on. If Windows offers to initialize or format a drive that should have games on it, **cancel** and find out why. The cable or the drive may be at fault.
- Give the new drive a letter nothing else uses, late in the alphabet and away from the maker's. Never take a letter from an old drive. Ask the maker which letters their future expansions use.
- If an old drive lost its letter, find out what took it first. Giving it back is a step for the owner, in Disk Management, with the maker's help if they aren't sure.
- For a new startup or game drive that replaces an original, follow the maker's guide and `arcade-vendor-update`. For EHA, that is the [Omega drive guide](https://www.extremehomearcades.com/wiki/omega-drive-installation-guide).

### Graphics card, screens and marquee

- After a new card or screen, Windows may number the screens differently, and Big Box may open on the marquee. See `arcade-screens`. Update any script that finds a screen by its hardware ID.
- Use the same output for the same screen, and label the cables.
- For an active marquee you add yourself, EHA says setup is up to the owner, and that a game sometimes opens on the marquee.

### Controllers and adapters

- Add one at a time. A new controller can become player 1. See `arcade-player-order`.
- On EHA machines, a wireless controller has to be on and paired **before** the game starts.
- Match the adapter's driver to its exact hardware ID, not to its name on the box.

## 5. If it isn't better, or something broke

Go back first, and think afterward: power off, put the old part back, and check that everything works as before. Then look at the reason. If the arcade doesn't start even with the old part, check the cables that were touched, then call the maker.

## Seen in practice

An older wireless controller adapter still worked, but its driver was from 2015. Every crash record on that machine pointed to that driver. It is the **likely** cause of the crashes and not a proven one, because the test without the adapter wasn't finished. A newer driver on the same PC was for a different model that looks alike, and it was rightly left alone. The lesson for buying: check the exact model number, and that its driver is still kept up to date.

The rest comes from makers' documentation and careful practice. It hasn't been followed through a real upgrade yet.
