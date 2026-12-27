---
name: arcade-collections
description: Create and organize LaunchBox and Big Box playlists, such as favorites, fighting games, party games, kid-safe picks or games for one player's tastes, without moving or deleting games. Use when the owner wants a new category, wheel or list on their arcade menu.
license: MIT
---
# Game collections

Load `arcade-safety` first. If it isn't available, stay read-only and tell the owner.

A playlist only points at games. Making one never moves, copies or deletes a game. Tell the owner that.

The playlist file itself has to go in LaunchBox's `Data` folder, which is usually on an original drive. Say so when you ask. New logos or videos for it can start on the owner's drive, and only what LaunchBox needs is copied in.

1. **Agree on the rule.** What belongs, what doesn't, about how many, and where it goes on the wheel. Suggest a one-line rule, such as "two players, one round under five minutes".
2. **Search what they already own.** Read the platform files in `LaunchBox\Data\Platforms`. Don't list games they don't have.
3. **Handle duplicates.** Choose the copy with controls that work. Ask if you can't tell.
4. **Show the list before you build it.** Mark the ones you're unsure of.
5. **Close Big Box and LaunchBox.** Then start a tracked change, with the new playlist file as `-NewPath`.
6. **Copy the shape of a playlist that works on this machine.** Give the new one its own ID. Each entry must match a real game's ID and platform.
7. Complete the change, open Big Box, and ask the owner to find the list and start a few games.

For a kid-safe list, say that you went by titles and ratings and that a parent should look it over. It is a list, not a lock.

## Seen in practice

A new playlist vanished. It had been added while Big Box was open, and Big Box removed it on exit. The same file added with Big Box closed stayed. New lists were kept beside Favorites by setting each one's Sort Title.
