# Permissions: decide what the agent can reach

[Home](../README.md) · [Install](install.md) · **Permissions** · [Roadmap](roadmap.md) · [Contributing](../CONTRIBUTING.md)

There are two locks. Set both.

1. **The toolkit's mode**, from `SETUP.cmd`. The toolkit's scripts refuse to go beyond it, and the agent is told to follow it. But an agent can run other commands that these scripts never see.
2. **Your AI app's own permission setting.** This is the stronger lock, because the app itself decides what runs.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/modes-dark.svg">
  <img src="images/modes-light.svg" width="800" alt="Look only changes nothing. Chosen folders changes only the folders you name. Full PC can change it all, asking each time.">
</picture>

## In plain words

- **"Ask me first"** means the app stops and shows you each step. This is the most useful setting for an arcade, as long as you read before you click.
- **"Read only"** or **"Plan"** means it can look, but not change.
- **"Auto"** means the app decides for you what is safe. Leave it off for the arcade, at least at first.
- **"Full access"** or **"Bypass"** means nobody checks. You don't need this, even for Full PC mode.

When a prompt appears, ask yourself: do I know what this is for? If not, say no and ask, "Explain this step in plain words." A good agent never minds.

## Settings that match each mode

These apps change often. The names below come from their documentation in December 2026, so look for the closest match.

| App | Look only | Chosen folders | Full PC | Can it really lock the agent into folders on Windows? |
|---|---|---|---|---|
| **Claude Code**, and Code in Claude Desktop | **Plan**, or **Manual** and approve only steps that read | **Manual** | **Manual** | **No.** It asks, but a command you approve can reach the whole PC. Its sandbox doesn't run on Windows itself |
| **Codex** | **Read-only** | Edits in the workspace, asking for the rest | The same, and approve each step outside it | **Yes, mostly.** It has a Windows sandbox. Steps you approve can go beyond it |
| **Gemini CLI** | **Plan** | **Default** | **Default** | **Not by default.** It lists a Windows sandbox option, which we haven't tried |
| **GitHub Copilot in VS Code** | **Manual permissions**, and approve only steps that read | **Manual permissions** | **Manual permissions** | **Not usually.** Its Windows sandbox is experimental and needs a recent Windows 11 |
| **Cursor** | We couldn't check its current settings | Choose the option that asks every time | The same | Check Cursor's documentation |

Look at the setting **before your first message**. Some apps start in an automatic mode, and may remember the last one you used.

Strict read-only settings can also block the toolkit's checkup scripts or stop it saving backups. If that happens, switch to the setting that asks each time, and approve only those steps.

### Where to find it

- **Claude Desktop:** the mode selector under the message box. [Documentation](https://code.claude.com/docs/en/desktop)
- **Claude Code in a terminal:** press Shift+Tab to change mode. [Documentation](https://code.claude.com/docs/en/permission-modes)
- **Codex:** the permissions control under the message box, or `/permissions` in a terminal. Extra folders go under `writable_roots` in its settings. [Documentation](https://developers.openai.com/codex/agent-approvals-security)
- **Gemini CLI:** Shift+Tab, or `/settings`. [Documentation](https://geminicli.com/docs/cli/plan-mode/)
- **Copilot:** the permissions picker in the chat box. [Documentation](https://code.visualstudio.com/docs/agents/run/approvals)

## An extra lock for Claude Code

Open the toolkit folder itself in Claude Code and it picks up the rules in `.claude/settings.json`. They start it in the mode that asks, block common commands that format or repartition drives, and always ask before deleting files or changing the registry. They match commands by name, so they catch mistakes, not every possible route.

They don't apply if you open a different folder or installed only the skills. To use them everywhere, copy the rules into your own Claude settings.

## If you work with agents every day

Full PC with "until I change it" is there for you. It saves running setup for each job. The agent still has to ask before each change, keep copies, and stay off the never-do list. Those habits cost seconds, and rebuilding an arcade costs days.

## Working on it from another room

If you control the agent from a phone or another computer, someone at the arcade can't see what is being approved, and you can't see who is playing. Ask first. Close the agent's app when you're done, because anyone at the arcade can use what you left open.

## If you change your mind

- **Less access:** run `SETUP.cmd` and choose 1, or tell the agent, "Go to Look only." It can lower its own access. It is told never to raise it.
- **Undo a change:** open the `Changes` folder in your backups, find the date, and double-click `UNDO.cmd`. This works in every mode, without the agent.
- **Stop everything:** close the AI app.
