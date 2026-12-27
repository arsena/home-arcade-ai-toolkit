<div align="center">

<p><img src="docs/images/banner.svg" width="1280" alt="Home Arcade AI Toolkit. Take charge of your arcade."></p>

**Fix it, upgrade it and make it yours, with an AI agent that backs up every file before changing it.**

[![Automated tests on practice files](https://github.com/arsena/home-arcade-toolkit/actions/workflows/test.yml/badge.svg)](https://github.com/arsena/home-arcade-toolkit/actions/workflows/test.yml)
[![Status: early version](docs/images/badge-status.svg)](#status)
[![Runs on Windows](docs/images/badge-platform.svg)](docs/install.md)
[![License: MIT](docs/images/badge-license.svg)](LICENSE)

[Get started](#get-started) · [Skills](#skills) · [Access modes](#you-choose-how-much-it-may-do) · [Protection](#how-it-protects-your-machine) · [Roadmap](docs/roadmap.md)

</div>

This toolkit teaches an AI agent to look after your home arcade the way a careful technician would. Describe what you want in plain words, and it helps you do it.

- **Get back to playing.** Track down crashes, black screens, wrong buttons and games on the wrong screen.
- **Make it better.** Add games, plan new parts, and take updates while keeping your own settings.
- **Make it yours.** Build playlists, save high scores and get ready for party night.
- **Stay in charge.** It starts with permission to look and nothing else, and asks before each change.

**Made for** Extreme Home Arcades (EHA) Omega systems first, and other Windows arcades that run LaunchBox / Big Box. **Works with** any agent that can read files and run commands, including Claude, Codex, Gemini CLI, Cursor and GitHub Copilot.

<a id="status"></a>

> [!IMPORTANT]
> **Early version, not yet run on a real arcade.** The scripts pass their automated tests on Windows with practice files. Start with the read-only checkup.

## How every job goes

**Look first. Back up. Leave a way back.**

<p align="center"><img src="docs/images/how-it-works.svg" width="848" alt="Look, back up, ask, change one thing, test. If it works, it is kept and logged. If not, it is undone."></p>

## Get started

1. **Download.** On the arcade PC, [get the ZIP](../../archive/refs/heads/main.zip) and extract it to a drive you added yourself, for example `P:\home-arcade-toolkit`. The scripts need no other software.
2. **Choose.** Double-click `SETUP.cmd` and answer three plain questions. If Windows warns about a downloaded file, you can open it in Notepad first to see what it does.
3. **Open** that folder in your AI agent, with approval prompts on.
4. **Paste** this, with your own backup folder:

```text
Read AGENTS.md and follow it.
My backups go in P:\Arcade-Backups.
Tell me which mode you are in,
then give my arcade a checkup.
```

[More ways to install](docs/install.md), including making the skills available in every folder.

## Skills

Say what you want in plain words, like these examples. The agent picks the skill.

| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; | FIX IT |
|:---:|:---|
| <img src="docs/images/icons/wont-start.svg" width="40" height="40" alt=""> | **[Won't start](skills/arcade-wont-start/SKILL.md)**<br>"LaunchBox says Settings.xml is corrupt." |
| <img src="docs/images/icons/crashes.svg" width="40" height="40" alt=""> | **[Crashes and freezes](skills/arcade-crashes/SKILL.md)**<br>"It keeps freezing. Find out why." |
| <img src="docs/images/icons/screens.svg" width="40" height="40" alt=""> | **[Wrong screen](skills/arcade-screens/SKILL.md)**<br>"Big Box opened on my marquee." |
| <img src="docs/images/icons/controls.svg" width="40" height="40" alt=""> | **[Buttons and lights](skills/arcade-controls/SKILL.md)**<br>"Block is on the wrong button." |
| <img src="docs/images/icons/game-fix.svg" width="40" height="40" alt=""> | **[One broken game](skills/arcade-game-fix/SKILL.md)**<br>"This one game goes to a black screen." |
| <img src="docs/images/icons/player-order.svg" width="40" height="40" alt=""> | **[Player order](skills/arcade-player-order/SKILL.md)**<br>"Player 1 and 2 swapped after a restart." |
| | **LOOK AFTER IT** |
| <img src="docs/images/icons/checkup.svg" width="40" height="40" alt=""> | **[Checkup](skills/arcade-checkup/SKILL.md)**<br>"Give my arcade a health check." |
| <img src="docs/images/icons/backup.svg" width="40" height="40" alt=""> | **[Backups](skills/arcade-backup/SKILL.md)**<br>"Am I properly backed up?" |
| <img src="docs/images/icons/audit.svg" width="40" height="40" alt=""> | **[Audit](skills/arcade-audit/SKILL.md)**<br>"What have I changed since I got this machine?" |
| <img src="docs/images/icons/safety.svg" width="40" height="40" alt=""> | **[Safety](skills/arcade-safety/SKILL.md)**<br>The rules and scripts all the other skills rely on. |
| | **ADD TO IT** |
| <img src="docs/images/icons/new-games.svg" width="40" height="40" alt=""> | **[New games](skills/arcade-new-games/SKILL.md)**<br>"I bought a game on Steam. Put it on my arcade." |
| <img src="docs/images/icons/hardware.svg" width="40" height="40" alt=""> | **[Hardware upgrades](skills/arcade-hardware/SKILL.md)**<br>"Will a bigger drive or a new graphics card fit?" |
| <img src="docs/images/icons/upgrade.svg" width="40" height="40" alt=""> | **[Software upgrades](skills/arcade-upgrade/SKILL.md)**<br>"Should I update my graphics driver?" |
| <img src="docs/images/icons/vendor-update.svg" width="40" height="40" alt=""> | **[Maker updates](skills/arcade-vendor-update/SKILL.md)**<br>"There's an Omega update. Don't let me lose my settings." |
| | **ENJOY IT** |
| <img src="docs/images/icons/party-night.svg" width="40" height="40" alt=""> | **[Party night](skills/arcade-party-night/SKILL.md)**<br>"Friends are coming Saturday. Get the arcade ready." |
| <img src="docs/images/icons/collections.svg" width="40" height="40" alt=""> | **[Playlists](skills/arcade-collections/SKILL.md)**<br>"Make a party games list next to Favorites." |
| <img src="docs/images/icons/high-scores.svg" width="40" height="40" alt=""> | **[High scores](skills/arcade-high-scores/SKILL.md)**<br>"Back up our scores and make a leaderboard." |
| <img src="docs/images/icons/bezels.svg" width="40" height="40" alt=""> | **[Bezels and picture shape](skills/arcade-bezels/SKILL.md)**<br>"The border covers part of the game." |
| <img src="docs/images/icons/light-guns.svg" width="40" height="40" alt=""> | **[Light guns](skills/arcade-light-guns/SKILL.md)**<br>"My second gun aims too far left." |

Skills that grew out of a real repair include a "Seen in practice" section, which also says what was never proven. The newer ones come from documentation and owners' reports, and say so.

## You choose how much it may do

It's normal to be nervous about letting an AI near a machine you've put this much into. You decide if it ever gets more than a look, and you can take it back at any time.

<p align="center"><img src="docs/images/modes.svg" width="848" alt="Look only changes nothing. Chosen folders changes only the folders you name. Full PC can change it all, asking each time."></p>

### Look only

**Best for** first-timers, and anyone who wants answers before action. **This is where everyone starts.**

- **You gain** checkups, crash investigation, audits, backups and clear advice, with nothing on the arcade changed.
- **It leaves out** the changes. You make those yourself, with its guidance.
- **If something goes wrong**, there are no toolkit changes to undo.

### Chosen folders

**Best for** owners who want fixes, with clear limits.

- **You gain** an agent that can fix buttons, playlists and menu files for you.
- **It leaves out** drivers, Windows settings, and anything outside your folders.
- **If something goes wrong**, the toolkit's changes stay in your folders and can be undone.

### Full PC

**Best for** experienced owners, or one bigger job. It lasts 4 hours, or until you change it if you prefer.

- **You gain** help with drivers, Windows settings and maker updates too, so you can look after nearly everything yourself.
- **It leaves out** nothing by folder, so a mistake could reach further.
- **If something goes wrong**, tracked file changes can be undone. Have a full image of the Windows drive for the rest.

**The same rules in every mode:** ask before each change, save a copy first, leave a way back, keep a log, and never format drives or delete games.

> [!TIP]
> **Two locks are better than one.** The mode is a rule the toolkit's scripts and instructions follow. Your AI app has its own permission setting, which decides what gets run at all. An agent that ignores its instructions is only stopped by the second one, so [set both to match](docs/permissions.md).

## How it protects your machine

- **Looks before it touches.** Checkups change nothing.
- **Asks before each change.** It also tells you what could go wrong.
- **Copies before every edit.** You get an `UNDO.cmd` to double-click. It shows what it will do and waits for you to type YES.
- **Keeps an audit log.** Every change it makes is listed in your backup folder. It can also show what changed since a starting point you saved.
- **Protects newer work.** Undo stops before wiping out something changed later.
- **Guards good backups.** Damaged files never replace them.
- **Leaves original drives alone.** New things go on your own drive whenever they can. If not, it explains why and asks first.
- **Refuses risky edits.** Its scripts won't edit Windows files, whole folders or linked paths, or anything while Big Box or LaunchBox is open.
- **Never closes your game.** It asks you to.

> [!WARNING]
> **What it can't promise.** These are careful instructions and careful scripts, not a lock. An agent with full access to your PC can still make a mistake. Keep your agent's approval prompts on, read what it asks, and have a full backup before big jobs. The software comes with [no warranty](LICENSE).

## Take part

See the [roadmap](docs/roadmap.md), or suggest a skill. Fixes from your own machine are very welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) first, because it explains what to leave out.

---

**Not affiliated.** This is an unofficial owner's project. It isn't made, endorsed or supported by Extreme Home Arcades, LaunchBox, Anthropic or any other company named here. It includes no games, BIOS files or licenses, and won't help you find them.

[MIT License](LICENSE)
