# Installing

[Home](../README.md) · **Install** · [Permissions](permissions.md) · [Roadmap](roadmap.md) · [Contributing](../CONTRIBUTING.md)

## Simplest: open the folder

Extract the toolkit to a drive you added and open that folder in your agent. `AGENTS.md` tells the agent what to do. Claude Code and Gemini CLI find it through `CLAUDE.md` and `GEMINI.md`. If your agent doesn't pick it up, ask it to read `AGENTS.md`.

Nothing is installed, and deleting the folder removes it. Keep your backup folder separate, so that deleting the toolkit never touches your backups.

## Available in every folder

Install **all** the skills together. The others depend on `arcade-safety`.

If you have Node.js, this installer supports many agents:

```
npx skills add arsena/home-arcade-ai-toolkit
```

Or copy everything inside `skills` to your agent's own folder. In Windows, `~` is your user folder.

| Agent | Folder |
|---|---|
| Claude Code | `~/.claude/skills/` |
| Codex | `~/.agents/skills/` |
| Gemini CLI | `~/.agents/skills/` or `~/.gemini/skills/` |
| GitHub Copilot | `~/.copilot/skills/` |
| Cursor | `~/.cursor/skills/` |

These places change now and then, so check your agent's documentation if a skill doesn't show up. These folders are normally on the Windows drive. If you want to leave the original drives alone, use the simplest way above.

## Settings for your agent

- Run `SETUP.cmd`, then [set your app's own permissions to match](permissions.md). If you installed only the skills, run `Set-ArcadeMode.ps1` from `arcade-safety\scripts` in a PowerShell window instead.
- Keep approval prompts **on**. Some apps now start in a mode that decides for you, so look before your first message.
- Clear any global keyboard shortcut the agent's app sets. Arcade buttons often send keys such as Ctrl, Alt and Space, which can open the app in the middle of a game.
- Close the agent when you play, and when guests are over.

## Chat apps that can't run commands

You can still paste `skills/arcade-safety/SKILL.md` and the skill you need into the chat. The agent can guide you while you do the steps yourself.
