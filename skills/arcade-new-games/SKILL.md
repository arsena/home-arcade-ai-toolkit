---
name: arcade-new-games
description: Add new games to a home arcade running LaunchBox or Big Box, including Steam and other PC games and emulated games the owner has the right to use, with artwork, buttons, lights and the correct screen. Use when the owner wants to add, import or install a game, or an added game doesn't show up.
license: MIT
---
# Adding new games

Load `arcade-safety` first. If it isn't available, stay read-only and tell the owner.

**Only games the owner has the right to use.** Bought PC games, free homebrew, and copies they are allowed to make are fine. Don't help find or download anything else, and don't suggest where to look. If you can't tell, ask once, plainly.

**Mode:** you need Chosen folders or Full PC to do this for the owner. In Look only, prepare everything and guide them while they click.

## 1. Before

1. **What is it?** The exact title, version and system, and how many players.
2. **Is it already here?** Search the platform files in `LaunchBox\Data\Platforms`. Big arcades often hold a game several times, or hide it. A better copy may only need a playlist. See `arcade-collections`.
3. **Which emulator?** Use the one this arcade already uses for that system. Read `LaunchBox\Data\Emulators.xml` to see which one is the default. For MAME, the game set has to match the MAME version, or it may not start.
4. **Will the panel do?** Check what the game needs: buttons, two sticks, a mouse, a wheel, a light gun or a gamepad. Say so now if this panel can't play it well.
5. **Where will it go?** The owner's own drive, in a clear folder such as `P:\Arcade\Games\<system>`. Check the space, with room for artwork.
6. **Back up LaunchBox** with `Backup-LaunchBoxData.ps1`, and note the folder. You need it for the check in step 5.

Start with **one game**. Even if there are fifty, get one right from start to finish, then three to five, then the rest.

## 2. Put the game in place

- Copy it to the owner's drive. Leave the original copy where it was.
- For a PC game, let the store or installer put it on the owner's drive. Start it once from Windows, as the arcade's usual user, and get past every first-run window: sign-in, updates, graphics settings.
- For an emulated game, open it straight in the emulator first. If it doesn't run there, fix that before LaunchBox comes into it.

## 3. Add it to the menu

Close Big Box, and open LaunchBox on the desktop. Use LaunchBox's own import, not hand edits of its data files. LaunchBox explains [which import to choose](https://feedback.launchbox-app.com/help/articles/7016587-choosing-the-right-way-to-import-your-games):

| Game | In LaunchBox, under **Tools > Import** |
|---|---|
| One or a few emulated games | **ROM Files > Single Platform** |
| Steam, GOG, Epic and others | That store's own importer |
| One PC program or odd case | **Manually Add Game** |

In the [Single Platform steps](https://feedback.launchbox-app.com/help/articles/9487759-single-platform-imports), these choices matter most:

- **Platform:** the exact name this arcade already uses. A slightly different name makes a second wheel.
- **Emulator:** **Manual setup**, and pick the one already here. **Automatic setup** may download another.
- **Files:** **Use files in their current location**. Don't choose Move. It can break other things that use the files.
- **Duplicates:** leave **Force importing duplicate games** off.
- **Review:** remove anything the owner didn't ask for before pressing Finish.

An imported store game can be in the menu without being installed. Check that it is.

**Artwork and video:** let LaunchBox fetch them for the new game only, and limit how many. They normally go into LaunchBox's own folders, which are often on an original drive, so tell the owner. A manual, a video and pictures for thousands of games can fill a drive.

## 4. Set it up for the arcade

One at a time, and only if it needs it:

- **Buttons:** for this game only. See `arcade-controls`.
- **Leaving the game:** the owner must be able to get back to the menu from the panel, without a keyboard. Test this early. PC games often fail here.
- **Button lights:** the lighting program may need to learn about the new game. Check its own instructions.
- **Screen:** the game opens on the main screen and the marquee stays the marquee. See `arcade-screens`.
- **Marquee picture and borders:** see `arcade-bezels` for the borders.
- **Light guns:** see `arcade-light-guns`.

## 5. Test and record

1. Run `Compare-ArcadeBackup.ps1` with the backup from step 1. The changes should fit what you did: that platform's file, and a few settings LaunchBox saves. If other platforms changed, find out why before going on.
2. Ask the owner to play it **from Big Box**: find it on the wheel, start it, play with every button, hear the sound, leave, then start it again. Test each player.
3. Restart the arcade, and check that it is still there.
4. Log it, because LaunchBox made the change and the toolkit didn't see it:

   ```
   Add-ArcadeLogEntry.ps1 -Kind manual-change -What "Added <game> to <platform>" -Where "<game folder>|<platform file>" -Undo "Delete the entry in LaunchBox" -Basis "done with the owner" -BackupRoot "P:\Arcade-Backups"
   ```

5. Add it to `MY-SETUP.md`, so a maker update doesn't lose it. Offer to put it in a playlist.

## Taking a game out again

In LaunchBox, choose the game and delete the entry. Read each question. **Delete associated media** remembers its last state, and may remove pictures other games share. If LaunchBox offers to delete the game file, answer **No**: that can't be undone. See [LaunchBox's page](https://feedback.launchbox-app.com/help/articles/0943546-removing-and-re-importing-games-safely). Don't restore the whole backup just to remove one game, because that also undoes everything since.

## When it doesn't work

| Symptom | Check |
|---|---|
| Not on the wheel | Platform name, hidden or filtered, Big Box not restarted |
| Listed twice | Imported twice, or another copy was there already |
| Wrong picture or title | Matched to another game. Correct that entry only |
| Starts outside Big Box but not inside | The emulator, core or command line in the entry |
| Works until the next restart | The owner's drive came up late or with another letter |
| Anything else | `arcade-game-fix` |

This skill is built from LaunchBox's documentation. It hasn't been tried on a real arcade yet.
