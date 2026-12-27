---
name: arcade-crashes
description: Investigate freezes, blue screens, sudden restarts and unclean shutdowns on a home arcade PC using Windows logs and crash records, without changing anything. Use when the arcade freezes, restarts by itself, shows a blue screen or keeps corrupting files.
license: MIT
---
# Freezes and blue screens

Load `arcade-safety` first. If it isn't available, stay read-only and tell the owner.

## Collect, read-only

1. Run `Get-ArcadeReport.ps1 -Days 180`.
2. Make a timeline of unclean shutdowns, blue screens and drive errors. Ask the owner what they were doing, and about power cuts, heat and new hardware.
3. If `C:\Windows\Minidump` has files, copy them to the backup folder and read the copies. Use Microsoft's debugger if it is there. Ask before installing it. Crash records can hold bits of private memory, so don't upload them anywhere.
4. For each one, note the stop code and the driver it points to.

## Weigh the evidence

- One record naming a driver is a hint. Every record naming the same one is strong evidence, but it is still not proof.
- `ntoskrnl.exe` is Windows itself, and is usually the victim.
- Different drivers each time suggest memory, power, heat or a drive.
- A freeze with no blue screen and no record may have a separate cause. Don't fold it into the same story.

Tell the owner three things: what is proven, what is a guess, and the one test that would tell you the most.

## Test the suspect

Choose the test that is easiest to reverse:

1. Unplug the suspect device, with the PC off, and play for several days.
2. Only if that helps, look for a newer driver, from the maker of the hardware, for its exact hardware ID. A newer driver for a similar model is not a match.
3. Memory, power or heat tests come next. Ask the owner to do anything inside the cabinet, or send them to the maker.

Write the start date and what counts as success in the notes. A few quiet hours prove nothing if crashes come weekly. Crashes can blank files, so make sure a backup exists before the test, and see `arcade-wont-start` if the menu is already broken.

## Seen in practice

All five saved crash records on one machine pointed to the driver, dated 2015, of a wireless game controller adapter. The adapter was unplugged as a test. That is a likely cause and not a confirmed one: the result wasn't in when this was written, and three other shutdowns left no blue screen. A newer driver was already on the PC, but it was for a different model of the adapter, so it was left alone.
