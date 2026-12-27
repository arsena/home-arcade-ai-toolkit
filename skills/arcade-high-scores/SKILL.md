---
name: arcade-high-scores
description: Back up, restore and troubleshoot arcade high scores, and keep a household leaderboard for MAME and other games. Use when scores don't save, before an emulator update, after scores disappear, or when the owner wants a family scoreboard or tournament.
license: MIT
---
# High scores

Load `arcade-safety` first. If it isn't available, stay read-only and tell the owner.

A high score can be a real memory, and it can't be made again. **Back up before anything else**, and never clear, edit or replace a score without the owner's yes.

## Where they are

MAME keeps scores in different places, depending on the game and version. Look in the folder of each MAME copy in use, and in its settings:

| Folder | Holds |
|---|---|
| `nvram\<game>` | Games that saved their own scores |
| `hi` or `hiscore`, as `.hi` files | Games helped by the hiscore plugin |

The plugin saves under MAME's plugin data folder, set by `homepath`. See [Hiscore Support](https://docs.mamedev.org/plugins/hiscore.html). Other emulators keep scores in save files or save states. A game in two emulators has two sets of scores.

## Back up

1. Ask the owner to leave the game, because many scores are saved on exit.
2. Run this with the folders you found:

   ```
   Backup-ArcadeSettings.ps1 -Folder "D:\MAME\nvram|D:\MAME\hi" -AllTypes -BackupRoot "P:\Arcade-Backups"
   ```

   `-AllTypes` matters here, because many score files have no file extension. It skips files over 5 MB.
3. Tell the owner how many files were saved. On an EHA machine, **Backup Omega Content** also covers MAME high scores.

## Scores don't save

1. Which game, which emulator, and did they ever save?
2. Set a score, leave the game the normal way, and see if a file changed. Killing a game can lose its scores.
3. If the game needs the plugin, check that plugins are on, that `hiscore` is on in `plugin.ini`, and that its `hiscore.dat` suits this MAME version.
4. The plugin changes a game's memory directly, and MAME warns that it can upset a game. If one starts to misbehave, test it with the plugin off.
5. Starting a game from a saved state can bring back old scores.

## Restore, or move to a new version

Restore one game at a time, as a tracked change with the emulator closed. Score files can stop working between versions, so test one game in a copy before you move the rest. Keep the old version and its scores.

## Household leaderboard

Keep a simple file in the backup folder, `LEADERBOARD.csv`:

```
date,game,copy,player,score,note
```

1. Add only scores the owner tells you, or shows you in a photo. Read the numbers back before you save them.
2. Use the names players want to be shown. It stays on this machine unless the owner says otherwise.
3. Compare only like with like: the same copy of the game, with the same settings.
4. Before you add to the file, copy it. Never rewrite old rows.
5. On request, make a page or a printable list: the top three for each game, recent records, and who holds the most.

Some tools can read MAME's score files. Check that a tool is still kept up, and its license, before you suggest it. Let it read a copy.

This skill is built from documentation. It hasn't been tried on a real machine yet.
