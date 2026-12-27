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
| [arcade-new-games](skills/arcade-new-games/SKILL.md) | "I bought a game on Steam. Put it on my arcade." |
| [arcade-hardware](skills/arcade-hardware/SKILL.md) | "Will a bigger drive or a new graphics card fit?" |
| [arcade-party-night](skills/arcade-party-night/SKILL.md) | "Friends are coming Saturday. Get the arcade ready." |
| [arcade-player-order](skills/arcade-player-order/SKILL.md) | "Player 1 and 2 swapped after a restart." |
| [arcade-light-guns](skills/arcade-light-guns/SKILL.md) | "My second gun aims too far left." |
| [arcade-bezels](skills/arcade-bezels/SKILL.md) | "The border covers part of the game." |
| [arcade-high-scores](skills/arcade-high-scores/SKILL.md) | "Back up our scores and make a leaderboard." |
| [arcade-safety](skills/arcade-safety/SKILL.md) | The rules and scripts all the others rely on. |

Skills that grew out of a real repair include a "Seen in practice" section, which also says what was never proven. The newer ones come from documentation and owners' reports, and say so.

## You choose how much it may do

It's normal to be nervous about letting an AI near a machine you've put this much into. So the toolkit starts with permission to look and nothing else. You decide if it ever gets more, and you can take it back at any time.

| | Look only | Chosen folders | Full PC |
|---|---|---|---|
| **Best for** | First-timers, and anyone who wants answers before action | Owners who want fixes, with clear limits | Experienced owners, or one bigger job |
| **What you gain** | Checkups, crash investigation, audits, backups and clear advice, with nothing on the arcade changed | It can fix buttons, playlists and menu files for you | It can also help with drivers, Windows settings and maker updates, so you can look after nearly everything yourself |
| **What it leaves out** | You make the changes yourself, with its guidance | Drivers, Windows settings, and anything outside your folders | Nothing is off limits by folder, so a mistake could reach further |
| **If something goes wrong** | There are no toolkit changes to undo | The toolkit's changes stay in your folders and can be undone | Tracked file changes can be undone. Have a full image of the Windows drive for the rest |
| **How long it lasts** | Until you change it | Until you change it | 4 hours, or until you change it if you prefer |

**The same rules in every mode:** ask before each change, save a copy first, leave a way back, keep a log, and never format drives or delete games.

**Where to start:** Look only. Run a checkup and see how it explains your machine. Move up when you have a job that needs it, not before.

**Set it up in two minutes:** double-click `SETUP.cmd` in the toolkit folder. It asks three questions in plain language. Without it, the toolkit stays in Look only.

**Two locks are better than one.** The mode is a rule the toolkit's scripts and instructions follow. Your AI app has its own permission setting, which decides what gets run at all. An agent that ignores its instructions is only stopped by the second one, so [set both to match](docs/permissions.md).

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
2. Double-click `SETUP.cmd` and answer three questions. If Windows warns about a downloaded file, you can open it in Notepad first to see what it does.
3. Open that folder in your AI agent, with approval prompts on.
4. Paste this, with your own backup folder:

   > Read AGENTS.md and follow it. My backup folder is `P:\Arcade-Backups`. Tell me which mode you are in, then give my arcade a checkup.

[More ways to install](docs/install.md), including making the skills available in every folder.

## What's next

See the [roadmap](docs/roadmap.md), or suggest a skill. Fixes from your own machine are very welcome: read [CONTRIBUTING.md](CONTRIBUTING.md) first, because it explains what to leave out.

## Not affiliated

This is an unofficial owner's project. It isn't made, endorsed or supported by Extreme Home Arcades, LaunchBox, Anthropic or any other company named here. It includes no games, BIOS files or licenses, and won't help you find them.

[MIT License](LICENSE)
