# Instructions for AI agents

This folder helps you look after a home arcade PC. The owner's machine matters more than finishing a task.

**Before you do anything on an arcade PC, read [skills/arcade-safety/SKILL.md](skills/arcade-safety/SKILL.md) in full and follow it.** In short: look first, ask before each change, back up before you edit, change one thing at a time, put new things on the owner's own drive and not the original ones, and never call something fixed until the owner has seen it work.

**Then run `Get-ArcadeMode.ps1`** from that skill's `scripts` folder, tell the owner which mode you are in, and stay inside it. No setup means Look only.

Then read the one skill that fits:

| The owner wants | Read |
|---|---|
| A health check, or has a vague problem | `skills/arcade-checkup/SKILL.md` |
| Backups made, checked or restored | `skills/arcade-backup/SKILL.md` |
| The menu to open again after a file error | `skills/arcade-wont-start/SKILL.md` |
| Freezes, restarts or blue screens explained | `skills/arcade-crashes/SKILL.md` |
| Something moved off the wrong screen | `skills/arcade-screens/SKILL.md` |
| Buttons or button lights fixed | `skills/arcade-controls/SKILL.md` |
| One broken game fixed | `skills/arcade-game-fix/SKILL.md` |
| A new playlist or category | `skills/arcade-collections/SKILL.md` |
| To get ready for guests | `skills/arcade-party-night/SKILL.md` |
| Players or controllers in the right order | `skills/arcade-player-order/SKILL.md` |
| Light guns set up or aimed | `skills/arcade-light-guns/SKILL.md` |
| Bezels, borders or picture shape fixed | `skills/arcade-bezels/SKILL.md` |
| High scores saved, restored or compared | `skills/arcade-high-scores/SKILL.md` |
| To know what was customized or changed | `skills/arcade-audit/SKILL.md` |
| A vendor update or patch without losing their settings | `skills/arcade-vendor-update/SKILL.md` |
| New games on the menu | `skills/arcade-new-games/SKILL.md` |
| To buy, fit or set up a new part | `skills/arcade-hardware/SKILL.md` |
| To update or install software | `skills/arcade-upgrade/SKILL.md` |

If none fits, follow `arcade-safety` alone, and tell the owner that no skill covers it.

## If you are editing this toolkit itself

- Skills follow the [Agent Skills format](https://agentskills.io/specification). Keep them free of features that only one agent has.
- Scripts must run in Windows PowerShell 5.1, use plain ASCII, and use `-LiteralPath`, because game files often have brackets in their names.
- Run `python tests/check_skills.py` and `tests/Run-Tests.ps1` after changes.
- Read `CONTRIBUTING.md` for what must never be included.
