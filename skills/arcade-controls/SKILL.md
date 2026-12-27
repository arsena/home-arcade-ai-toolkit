---
name: arcade-controls
description: Check and fix arcade button mappings, joystick layouts and RGB button lights for games in MAME, HBMAME, Final Burn Neo, TeknoParrot and other emulators, including LEDBlinky. Use when a button does the wrong thing, a fighting game layout feels wrong, or lights don't match the controls.
license: MIT
---
# Buttons and lights

Load `arcade-safety` first. If it isn't available, stay read-only and tell the owner.

## Before changing anything

1. **Draw the panel.** Ask the owner to name each button by position. Repeat it back and save it in the notes. Two arcade panels are rarely alike.
2. **Find every copy of the game.** The same title is often in several emulators, each with its own controls. Ask which menu they start it from.
3. **Find what each button sends.** Many panels act as a keyboard. Arcade buttons may send Ctrl, Alt and Space, which can also trigger shortcuts in other programs.
4. **Show a table:** position, what it does now, what it would do. Wait for a yes.

## Change the smallest thing

- Change one game's own settings, not the emulator's defaults. In MAME that is **Input (this Machine)**, never the general inputs.
- Don't reprogram the button board (I-PAC and the like) to fix one game. It changes every game.
- Close the emulator first. It can write its settings back as it exits. Name it in `-MustBeClosed`.
- Do both players.
- Lights come after buttons. LEDBlinky reads color changes only when it starts, so restart Big Box before you judge them.

## Test

You can't press the buttons. Give the owner a short list: the game, the exact menu it is in, and each button with what should happen. If one is wrong, ask what it did do.

## Reviewing many games

Do a read-only audit first and give the owner the list. Ask which games they play. Fix those, not everything.

## Seen in practice

- A fighting game was correct in one emulator and wrong in another. Changing eight copies of one series, both players, fixed it, and the owner confirmed it on the machine.
- Pressing three punches at once opened an AI assistant's window mid-game, because the buttons sent the assistant's Ctrl+Alt+Space shortcut. The fix was to remove the shortcut, not to remap the panel.
