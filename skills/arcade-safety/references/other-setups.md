# Other home arcade setups

## Windows with LaunchBox or Big Box

Everything in this toolkit applies. Give the scripts `-LaunchBox` if it isn't in a usual place. LaunchBox makes its own data backups in `LaunchBox\Backups` when it starts and closes, and keeps the newest 25 automatic ones. They cover the `Data` folder only: no games, artwork, themes, emulator settings or saves. [LaunchBox's page](https://launchbox.featurebase.app/help/articles/4521068-backing-up-and-restoring-your-launchbox-setup)

## Windows with another menu (HyperSpin, RetroBat, RetroFE, Attract-Mode, CoinOPS)

The rules, `Start-ArcadeChange.ps1`, `Undo-ArcadeChange.ps1` and `Backup-ArcadeSettings.ps1` work on any files. The LaunchBox scripts do not. Pass the menu's program name with `-MustBeClosed`, because the scripts only know Big Box and LaunchBox. Find out where this menu keeps its settings before you propose anything. Not tested yet.

## Batocera, RetroPie, Recalbox and other Linux systems

Follow the rules only. The scripts are for Windows. Use the system's own backup tool, copy each file before you edit it, and keep a written undo.

## Consoles and closed cabinets (Arcade1Up, AtGames)

Give advice only. Don't help modify firmware from this toolkit.
