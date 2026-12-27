---
name: arcade-bezels
description: Fix bezels, borders and picture shape in MAME and RetroArch games on a home arcade, including stretched, squashed, cropped or tiny pictures and artwork that covers the game. Use when a game doesn't look right or the owner wants bezels added or removed.
license: MIT
---
# Bezels and picture shape

Load `arcade-safety` first. If it isn't available, stay read-only and tell the owner.

## Agree on what "right" means

Most arcade games had a 4:3 screen, or 3:4 for tall games such as Pac-Man. On a wide TV, the correct shape leaves space at the sides. That is where a bezel goes. Ask which the owner prefers: correct shape, or a full screen with stretching. Both are fine. It's their arcade.

Then ask for a **photo of the game now**, with the game, the emulator and the menu entry it was started from. Keep it as the "before".

## Find the cause

1. Is it one game, one system, or everything? If everything looks wrong, check Windows first: 1920 x 1080 at 100% scaling on an EHA machine, and the TV's own picture size or overscan setting.
2. Find which layer draws the bezel. There may be two: the emulator's artwork and a separate tool.
3. Read the settings that apply. A game's own file beats the general one.

## MAME

Settings load from general to specific, and the later one wins: `mame.ini`, then `horizont.ini` or `vertical.ini`, then others, then the game's own `.ini`. See [the full order](https://docs.mamedev.org/advanced/multiconfig.html).

| Setting | What it does |
|---|---|
| `keepaspect 1` | Keeps the true shape. This is the default |
| `artwork_crop 1` | Lets the game fill the height and puts artwork in the side space. Try this when the bezel makes the picture small |
| `unevenstretch 0` | Whole-number scaling: sharper, but smaller |

**Try it before you save it.** In the game, press Tab and open **Video Options**. The owner can switch between views there and see the result at once.

If a bezel covers part of the game, its layout doesn't match. Try another view, or that game's other artwork. Don't edit the artwork file.

## RetroArch

- The picture shape is under **Settings > Video > Scaling**. "Core provided" is usually right.
- The bezel is under **Settings > On-Screen Display > On-Screen Overlay**.
- Save for one game with **Quick Menu > Overrides > Save Game Overrides**. See [Overrides](https://docs.libretro.com/guides/overrides/).
- RetroArch can save its general settings when it closes. Take care that a test for one game doesn't become the setting for all of them.

Menu names differ between versions.

## Change it

1. One game first. Start a tracked change with that game's settings file, or with `-NewPath` if it has none. Close the emulator.
2. Never overwrite a whole artwork or bezel folder. New artwork goes in its own folder on the owner's drive, and only from a source that allows it. MAME's `artpath` can list more than one folder, so add the new one and keep the original. If the emulator can only use its own folder, ask first.
3. Take an "after" photo and compare: is all of the game visible, scores and corners included? Are circles round?
4. When the owner is happy, offer the same change for similar games, in small groups. Tall and wide games need different settings.

Changing the picture shape can throw off light gun aim. Test one gun game afterward.

This skill is built from the emulators' documentation. It hasn't been tried on a real machine yet.
