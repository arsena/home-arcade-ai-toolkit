# Home Arcade Toolkit

Skills and safety scripts that help an AI agent look after your home arcade, carefully.

Your arcade took a lot of money, time or love to set up. This toolkit teaches an AI agent to work on it the way a careful technician would: look first, explain, back up, ask, change one thing, test, and always leave a way back.

It is written first for **Extreme Home Arcades (EHA) Omega** systems, and also fits other Windows arcades that run **LaunchBox / Big Box**. It works with any agent that can read files and run commands, including Claude, Codex, Gemini CLI, Cursor and GitHub Copilot.

> **Status: early version.** The scripts pass their automated tests on Windows with practice files. They have not yet been run on a real arcade. Start with the read-only checkup.

## What it can help with

| Skill | Ask for it like this |
|---|---|
| [arcade-checkup](skills/arcade-checkup/SKILL.md) | "Give my arcade a health check." |
| [arcade-backup](skills/arcade-backup/SKILL.md) | "Am I properly backed up?" |
| [arcade-wont-start](skills/arcade-wont-start/SKILL.md) | "LaunchBox says Settings.xml is corrupt." |
| [arcade-crashes](skills/arcade-crashes/SKILL.md) | "It keeps freezing. Find out why." |
| [arcade-screens](skills/arcade-screens/SKILL.md) | "Big Box opened on my marquee." |
| [arcade-controls](skills/arcade-controls/SKILL.md) | "Block is on the wrong button." |
| [arcade-game-fix](skills/arcade-game-fix/SKILL.md) | "This one game goes to a black screen." |
| [arcade-collections](skills/arcade-collections/SKILL.md) | "Make a party games list next to Favorites." |
| [arcade-upgrade](skills/arcade-upgrade/SKILL.md) | "Should I update my graphics driver?" |
| [arcade-audit](skills/arcade-audit/SKILL.md) | "What have I changed since I got this machine?" |
| [arcade-vendor-update](skills/arcade-vendor-update/SKILL.md) | "There's an Omega update. Don't let me lose my settings." |
| [arcade-party-night](skills/arcade-party-night/SKILL.md) | "Friends are coming Saturday. Get the arcade ready." |
| [arcade-player-order](skills/arcade-player-order/SKILL.md) | "Player 1 and 2 swapped after a restart." |
| [arcade-light-guns](skills/arcade-light-guns/SKILL.md) | "My second gun aims too far left." |
| [arcade-bezels](skills/arcade-bezels/SKILL.md) | "The border covers part of the game." |
| [arcade-high-scores](skills/arcade-high-scores/SKILL.md) | "Back up our scores and make a leaderboard." |
| [arcade-safety](skills/arcade-safety/SKILL.md) | The rules and scripts all the others rely on. |

Skills that grew out of a real repair include a "Seen in practice" section, which also says what was never proven. The newer ones come from documentation and owners' reports, and say so.

## How it protects your machine

- **It looks before it touches.** Checkups change nothing.
- **It asks before each change**, and tells you what could go wrong.
- **Every file edit starts with a checked copy.** You get an `UNDO.cmd` to double-click. It shows what it will do and waits for you to type YES.
- **It keeps an audit log** of every change it makes, in your backup folder, and can show what changed since a starting point you saved.
- **Undo notices newer changes.** It stops before wiping out something changed later.
- **Damaged files never replace good backups.**
- **New things go on your own drive** whenever they can, so the drives your machine came with stay as the maker set them up. If something has to go on an original drive, the agent explains why and asks first.
- **The scripts refuse** to edit Windows files, whole folders or linked paths, and refuse to edit while Big Box or LaunchBox is open.
- **It never closes your game.** It asks you to.

**What it can't promise:** these are careful instructions and careful scripts, not a lock. An agent with full access to your PC can still make a mistake. Keep your agent's approval prompts on, read what it asks, and have a full backup before big jobs. The software comes with [no warranty](LICENSE).

## Get started

1. On the arcade PC, [download the ZIP](../../archive/refs/heads/main.zip) and extract it to a drive you added yourself, for example `P:\home-arcade-toolkit`. No other software is needed for the scripts.
2. Open that folder in your AI agent, with approval prompts on.
3. Paste this:

   > Read AGENTS.md and follow it. My backup folder is `P:\Arcade-Backups`. Give my arcade a checkup. Only read, and don't change anything.

[More ways to install](docs/install.md), including making the skills available in every folder.

## What's next

See the [roadmap](docs/roadmap.md), or suggest a skill. Fixes from your own machine are very welcome: read [CONTRIBUTING.md](CONTRIBUTING.md) first, because it explains what to leave out.

## Not affiliated

This is an unofficial owner's project. It isn't made, endorsed or supported by Extreme Home Arcades, LaunchBox, Anthropic or any other company named here. It includes no games, BIOS files or licenses, and won't help you find them.

[MIT License](LICENSE)
