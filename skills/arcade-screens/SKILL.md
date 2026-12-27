---
name: arcade-screens
description: Fix a home arcade menu, game or window that opens on the marquee or the wrong monitor, including Big Box, MAME and TeknoParrot games. Use when screens are swapped, the main screen is black while the marquee shows the game, or display order changes after a restart.
license: MIT
---
# Wrong screen

Load `arcade-safety` first. If it isn't available, stay read-only and tell the owner.

## Find out what happens

1. Ask which screen is which, whether any screens show the same picture, and if everything was switched on when the PC started.
2. Work out how far it goes: the whole menu, one emulator, or one game.
3. Record each screen's hardware ID, size and position. **Never rely on display numbers.** Windows can renumber screens at any start.
4. Read the startup items and scripts. Earlier fixes may be fighting each other.

## Common causes

| What the owner sees | Look at |
|---|---|
| The menu is on the marquee after starting with the TV off | Windows made the marquee the main screen because the TV wasn't there. Big Box remembers a screen by number only |
| One game goes to the marquee | The game starts minimized or picks the leftmost screen. Check its own display setting first |
| MAME games go to the wrong screen | A fixed screen number in `mame.ini`. The Auto setting follows Windows's order, which may not be the main screen |
| The mouse can't reach the marquee | Often a cursor-lock tool put there on purpose. Leave it on |

## Fix it, least invasive first

1. Turn on the main screen before the PC. Sometimes that is all it takes.
2. Use the program's own monitor setting.
3. A small script that finds the main screen **by hardware ID**, then moves the window there. Run it for that one game, or at startup before Big Box. Keep it on the owner's drive, make it write a log, and make it give up safely if the screen isn't found.

Track every edited file, and write an undo for any startup item. Don't disable or unplug the marquee as a shortcut.

## Test

Restart twice: once with every screen on, and once with the main screen off, if the owner agrees. Say which cases you did not test. A screen in standby may still look connected to Windows, so it isn't the same as an unplugged one.

## Seen in practice

- A startup script that picks the play screen by hardware ID before Big Box opens. The menu has come up correctly since. In those starts Windows already had the order right, so the correcting step had only run in a simulation.
- One TeknoParrot game started minimized, then went full screen on the marquee. A script tied to that game alone moves it to the play screen, and the owner confirmed it.
- An older script that set fixed display numbers had to be retired, because Windows changed the numbers.
