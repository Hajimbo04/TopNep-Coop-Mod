# Dimension Tripper Neptune: TOP NEP - Local Co-op Mod

A local 2-player co-op mod for **[Dimension Tripper Neptune: TOP NEP](https://store.steampowered.com/app/1798780/Dimension_Tripper_Neptune_TOP_NEP/)**.

## Why

After my [previous co-op mod](https://github.com/Hajimbo04/SGSET-Coop), I wanted to make more, and at the same time delve into the GameMaker engine. This game is already in my Steam library and the game itself is quite fun, so I added local 2 player co-op to it.

## What This Mod Adds

- **Co-op Switch in the Main Menu:** Choose **start game!**, turn **co-op** on, then pick a difficulty. With co-op off, the game works like the original.
- **Character Select for Both Players:** Each player can be Neptune, one of 8 goddesses, Ram or Rom. Both can pick the same one. Only the looks and shots change.
- **Revive or Shared Health:** In Normal, **death: revive** brings a downed player back after 5 seconds, and **death: shared** gives both players one health bar. Hard is always shared.
- **Shared Camera:** Both players stay on one screen.
- **Smart Enemy Targeting:** Enemies that aim at you go for the closer player.
- **Co-op HUD:** Player 2 gets their own icon and health bar.
- **Player 2 Menu Control:** Player 2 can use the menus and pause the game.
- **Steam-Safe:** Co-op runs upload no leaderboard scores and unlock no Steam achievements or stats.

## Controls

> **Note:** You need a second controller for Player 2. The mod was tested with two of them.

| Action | P1 (Keyboard) | P1 (Gamepad 1) | P2 (Gamepad 2) |
|---|---|---|---|
| **Move** | Arrow Keys / `W A S D` | Left Stick / D-Pad | Left Stick / D-Pad |
| **Shoot** | `Z` / `Enter` | `A` / `RB` | `A` / `RB` |
| **Slash** | `X` | `B` / `LB` | `B` / `LB` |
| **Pause** | `Esc` | `Start` | `Start` |

## How to Install (For Players)

> **You need:** A legal Steam copy of *[Dimension Tripper Neptune: TOP NEP](https://store.steampowered.com/app/1798780/Dimension_Tripper_Neptune_TOP_NEP/)*.

1. Download the latest release ZIP from the [Releases page](https://github.com/Hajimbo04/TopNep-Coop-Mod/releases) and unzip it anywhere.
2. Run `Install_Coop_Mod.bat`.
3. It finds your game automatically. If it can't, drag your game folder into the window and press `Enter`.
   - The installer creates a separate folder called `TopNep_Coop\` inside your game folder and patches a copy of `data.win` using `xdelta3`. Your original Steam files are **not changed**.
4. Make sure Steam is open, then run **`TopNep_Coop\TOP NEP.exe`** directly.
   - Starting the game from Steam runs the original, without the mod.

> **Note:** The mod uses the same save file as the original game (`%LOCALAPPDATA%\topnep\savedata.ini`). Back it up if you care about it.

#### How to Uninstall
Just delete the `TopNep_Coop\` folder.

## Build from Source

This repository contains only the mod's scripts and build tools. You need your own copy of the game. The original game files are never changed.

## Bugs & Requests

If you find any bugs, crashes, or have an idea for a feature, feel free to open an issue.

## Credits

- **Original Game:** [Dimension Tripper Neptune: TOP NEP](https://store.steampowered.com/app/1798780/Dimension_Tripper_Neptune_TOP_NEP/), published by **Idea Factory International**.
- **Modding & Patching Tools:** The mod was made with [UndertaleModTool](https://github.com/UnderminersTeam/UndertaleModTool) and is installed with [xdelta](https://github.com/jmacd/xdelta). `xdelta3.exe` is included in the release ZIP under its own license.

## License

The documentation and other original files in this repository are released under the **MIT License**.

> **Note:** This is an unofficial fan mod and is not affiliated with or endorsed by the developers or publisher. It is shared as an `xdelta` patch that contains only the changes and needs your own copy of the game to work. No game files are included. All original game assets, characters, music, and code belong to their owners, and the MIT License does not cover them.
