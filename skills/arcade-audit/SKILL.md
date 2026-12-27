---
name: arcade-audit
description: Trace what has been changed on a home arcade PC, with an audit log, a saved starting point to compare against, and an estimate of what changed since the arcade came from its maker. Use when the owner asks what was customized, what changed, who changed it or when, before a vendor update, or after buying a used machine.
license: MIT
---
# Audit: what was changed here?

Load `arcade-safety` first. If it isn't available, stay read-only and tell the owner.

Three questions, three tools. Pick the one the owner is asking.

| Question | Tool | How sure |
|---|---|---|
| What has been done with this toolkit? | The audit log | Recorded as it happened |
| What changed since we saved a starting point? | Compare with the baseline | Certain that it changed, not who did it |
| What changed since the arcade arrived? | Estimate since delivery | Clues, for the owner to confirm |

None of these changes the arcade. They write only to the owner's backup folder. **Keep the results there.** They can show program names, folder names and habits. Don't post or upload them.

## The audit log

`AUDIT-LOG.txt`, in the `Audit` folder of the owner's backups, lists everything in date order. Show it with `Show-ArcadeLog.ps1`, and add `-Find "text"` to search.

- **Added by itself:** every tracked change, restore and undo, with its files and where the undo is.
- **Added by you, every time:** Windows settings, installed programs, drives, maker updates, and anything the owner says they changed by hand. Do it straight away, with the value before and after:

  ```
  Add-ArcadeLogEntry.ps1 -Kind windows-setting -What "Screen scaling" -Before "125%" -After "100%" -Undo "Settings > System > Display" -Basis "done with the owner" -BackupRoot "P:\Arcade-Backups"
  ```

`-Basis` says how it is known. Be honest: "owner confirmed", "owner remembers" and "guess from file dates" are different things. Correct a mistake by adding a new entry, never by editing the log. It is a record for the owner, not proof against tampering.

## Compare with a starting point

1. Save one now with `Save-ArcadeBaseline.ps1`. Include the emulator and lighting folders with `-Folder`, and give it a clear `-Name`. The best times are when the machine is new, and right after a maker update has been tested.
2. Later, run `Compare-ArcadeBaseline.ps1`. It sorts the differences into three groups:
   - **Explained:** a toolkit change or a log entry covers it.
   - **Probably normal use:** files that games and LaunchBox rewrite by themselves.
   - **Not explained:** ask the owner about these.
3. When the owner explains one, log it, and put the name shown by the script in `-Where`. It counts as explained from then on.

A starting point can't show anything that changed before it was saved. It is a list of what was there, not a backup. If the owner wants to go back, that needs `arcade-backup`.

## Estimate since delivery

For owners with no starting point. The result is a list of leads.

1. **Get the delivery date** from the order, the shipping email or a first photo. If the owner isn't sure, run `Get-LikelyCustomization.ps1` without a date, and it shows dates that may help.
2. **Look for an old copy.** It is far better evidence than dates. Check `LaunchBox\Backups` and any folder left by the maker or the owner for one from close to delivery. Extract it to a new folder on the owner's drive and pass its `Data` files with `-OldData`.
3. **Run it** with `-DeliveredOn`, the settings folders, and `-Save`.
4. **Read the warnings first.** If a drive was copied or replaced, or Windows was reinstalled, dates may say very little.

### What the evidence is worth

| Level | Means | For example |
|---|---|---|
| Strong | It really is different from an old copy | A playlist that wasn't in the backup from delivery week |
| Medium | A date that fits a later change | A program installed, or a settings file saved, after delivery |
| Weak | A date with an everyday explanation | A file games rewrite, or 300 files on one day |

Never say "you changed this". Even strong evidence shows only *that* it changed. It may have been the owner, a maker update, an expansion drive, a family member, a program or an earlier helper. And a missing finding doesn't prove that nothing changed.

### Go through it with the owner

1. Group the findings into things a person remembers: "your playlists", "Mortal Kombat buttons", "programs you added", "the day an update seems to have run". Don't read out 200 file names.
2. Ask about each group: yours, the maker's, or don't know? Begin with strong evidence, and leave the weak for last.
3. Ask what the tools can't see: Windows settings, the button board, themes, artwork, wiring and new parts.
4. Log what they confirm with `Add-ArcadeLogEntry.ps1`. Put the date in `-Happened`, and use "owner confirmed" or "owner remembers" as the basis. Log "don't know" as a note, not as a guess at the answer.
5. Write the owner's own changes in `MY-SETUP.md`, which `arcade-vendor-update` uses to protect them.
6. Save a starting point now, so nobody has to guess again.

Don't undo anything because it looks odd. An unexplained change may be the maker's fix, or what the owner likes best.

## Not proven yet

The scripts are tested on practice files. The estimate hasn't been tried on a real arcade, so its levels are careful judgment, not measured accuracy.
