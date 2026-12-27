---
name: arcade-checkup
description: Read-only health check for a home arcade PC. Use when the owner asks if the machine is healthy, wants routine maintenance, is about to upgrade or travel, has just bought a used machine, or describes a vague problem with no clear cause.
license: MIT
---
# Arcade checkup

Load `arcade-safety` first. If it isn't available, stay read-only and tell the owner. This skill changes nothing.

1. Run `Get-ArcadeReport.ps1` with the owner's backup folder. Any section marked `NOT CHECKED` is unknown, not healthy. Say so.
2. Compare it with the last checkup in `ARCADE-NOTES.md`. A change since then matters more than any single number.
3. If a starting point was saved, run `Compare-ArcadeBaseline.ps1` and mention anything not explained.
4. Ask what a PC can't see: strange noises, heat, sticky buttons, a flickering screen, loose cables.
5. Report in this order, in plain words:
   - **Needs attention now:** damaged files, no backup, new drive errors, repeated crashes.
   - **Keep an eye on:** rising trends, low space on the Windows drive.
   - **Looks fine:** one line.
6. Recommend one next step, and name the skill for it. Offer to save the summary to the notes.

## Reading the results

- **Drive errors:** Windows can call a drive healthy while its log is full of errors. The cause may be the drive, its cable, the port or the power. Back it up first, then investigate.
- **Two letters on one physical disk:** one can't back up the other.
- **A nearly full game drive** is often how it shipped. A nearly full Windows drive is a real problem.
- **Unclean shutdowns** include power cuts and someone holding the power button. Ask before calling them crashes.

## Yearly care

Suggest these to the owner. They do them with the machine off and unplugged: clear dust from vents, check that cables are seated, and test each button and stick. EHA warns against vacuuming the inside because of static, and says pedestals need watching for heat.
