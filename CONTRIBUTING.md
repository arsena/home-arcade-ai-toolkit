# Contributing

[Home](README.md) · [Install](docs/install.md) · [Permissions](docs/permissions.md) · [Roadmap](docs/roadmap.md) · **Contributing**

The best contributions are real problems from real machines.

## Share a fix

Tell us the symptom, the setup, what you checked, the cause, the fix, how you tested it and how to undo it. Say whether the cause was **proven** or a **guess**. A fix that failed is useful too.

## Leave out

- Names, emails, computer names, user names, serial numbers, network addresses and remote access details
- License files, keys and passwords
- Games, BIOS files, or links to them
- Crash dumps, which can hold private memory
- Full game lists

Replace real paths with examples such as `P:\Arcade-Backups`.

## Rules for skills and scripts

1. Every skill loads `arcade-safety` first, stays inside the owner's mode, and never loosens its rules.
2. Anything that changes files uses the tracked change scripts and has an undo.
3. A script that changes files shows its plan by default, and needs `-Apply` to act.
4. New behavior in a script needs a test, including one for what it should refuse.
5. Anything new goes on the owner's own drive whenever it can. If it can't, the skill says why and has the agent ask.
6. Don't claim support for a system nobody has tested.

## Test

```
python tests/check_skills.py
powershell -NoProfile -ExecutionPolicy Bypass -File tests\Run-Tests.ps1
```

The tests use a temporary folder and don't touch your arcade.
