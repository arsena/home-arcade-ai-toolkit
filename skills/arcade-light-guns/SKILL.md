---
name: arcade-light-guns
description: Set up, aim and troubleshoot light guns such as Sinden, Gun4IR, AimTrak and Retro Shooter on a home arcade PC with MAME, TeknoParrot and other emulators. Use when a gun is new, aims badly, moves the wrong player, won't reload or isn't detected.
license: MIT
---
# Light guns

Load `arcade-safety` first. If it isn't available, stay read-only and tell the owner.

## Start here

1. Ask for the exact make and model, how many, and whether they ever worked. Different makes work in different ways:

   | Type | Needs |
   |---|---|
   | Camera guns, such as Sinden | A bright border around the picture, and their own software running |
   | Infrared guns, such as Gun4IR, AimTrak and Retro Shooter | Sensor lights fixed around or near the screen |

2. Not bought yet? Use `arcade-hardware` first.
3. Find the maker's current instructions for that model, and follow them over this page. EHA lists its [supported guns and videos](https://www.extremehomearcades.com/wiki/light-guns).
4. If the gun needs its own software, put it on the owner's drive when it allows that. A driver has to go on the Windows drive, so explain that and ask.
5. Never flash a gun's firmware from here. If it's needed, the owner does it with the maker's tool and guide.

## One gun, one game

Get a single gun right in a single game before you touch the rest.

1. Plug in one gun, straight into the PC if you can. Run `Get-ArcadeDevice.ps1`. Guns often show up as a mouse.
2. **Aim outside any game first.** On the desktop, or in the maker's own test screen, does the pointer follow the gun? If not, the game isn't the problem.
3. Calibrate with the maker's tool, standing where the owner will really play.
4. Try one simple shooter in MAME. Check that the game's inputs use the gun, and that light gun input is on in its settings.
5. Test the center, all four corners, the trigger, and reload by shooting off the screen.
6. Then add gun two, and repeat. For who is player 1, see `arcade-player-order`.

Save the device list with `Get-ArcadeDevice.ps1 -Save` once it all works.

## When it's wrong

| Symptom | Check |
|---|---|
| The pointer doesn't move | Cable, power, the maker's software, sensor lights |
| Right in the middle, off at the edges | Calibration, screen scaling at 100%, picture stretched or cropped |
| Off by the same amount everywhere | Calibrate again. Sensors or the TV may have moved |
| Fine on the desktop, wrong in one game | That game's own calibration or test menu, and its picture shape |
| Jumps around | Sunlight, lamps, reflections, a dirty lens. For camera guns, a dim or cut-off border |
| Moves the other player | `arcade-player-order` |
| Won't reload | The gun's off-screen setting and the game's reload setting must agree |
| TeknoParrot game ignores it | That game's own input choice and button setup. Save there before leaving |
| Aim goes to the marquee | The pointer is crossing screens. See `arcade-screens` |

Change settings for one game, as a tracked change, with the emulator closed.

## Test

The owner has to do the aiming. Ask for ten shots at things they can see: how many hit, and where did the misses go? A pattern tells you more than "it's a bit off".

This skill is built from makers' and owners' documentation. It hasn't been tried with real guns yet.
