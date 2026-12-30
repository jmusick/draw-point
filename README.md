# Draw Point

Draw Point adds a small bow draw bar below the crosshair in Fallout 76. It fills while you hold Attack. The amber tick marks an estimated early release and the bar turns green at estimated full charge. Release Attack to hide the bar.

Draw Point recognizes regular and compound bows, including Burning Love. Press **F9** to switch between first- and third-person timing profiles after changing camera view. Draw Point saves the choice for next time; third-person is the default. The F9 notice also names the bow Draw Point sees, which helps when the bar doesn't show.

Download it from [Nexus Mods](https://www.nexusmods.com/fallout76/mods/4619) or the [GitHub Releases](https://github.com/jmusick/draw-point/releases).

## Install

1. Install [HUD Mod Loader](https://www.nexusmods.com/fallout76/mods/3144) and [xScal](https://www.nexusmods.com/fallout76/mods/4183) with the [Address Library](https://www.nexusmods.com/fallout76/mods/4298) for your game build. Draw Point reads the equipped weapon's keywords from xScal's inventory provider. xScal 0.5.39 and a current Address Library provide it.
2. Copy `DrawPoint.ba2` into the game's `Data` folder.
3. Add `DrawPoint.ba2` to your existing `[Archive]` list in `Fallout76Custom.ini` in `Documents\My Games\Fallout 76`. Use the same list as your HUD loader and put Draw Point before the loader. Keep any other archive entries.
4. Add `DrawPoint` on its own line in `Data\hudmodloader.ini`. Restart Fallout 76.

To uninstall, remove the archive and its two INI entries. The settings file can also be removed.

## Timing and controls

Draw Point measures the time since it observed the Attack button go down. The game controls the actual draw and firing. The bar can lead the animation if the previous shot is still recovering or an action interrupts the draw. First- and third-person profiles can use different early-release times.

| Bow | Third-person early tick | First-person early tick | Full charge |
| --- | --- | --- | --- |
| Regular | 670 ms | 1,270 ms | 1,400 ms |
| Compound | 760 ms | 1,340 ms | 2,000 ms |

The early tick marks the shortest hold that fires an arrow. Releasing before it cancels the draw. Holding past it adds power until full charge. The full-charge times come from the game's bow records, which also set a minimum of 30% power per shot for the regular bow and 50% for the compound bow.

Both compound ticks were measured in game with Burning Love. In third person, holds up to 664 ms never fired, and holds of 762 ms or more always fired. In first person, holds up to 1,267 ms never fired after a pause, and holds of 1,337 ms or more always fired. The regular-bow ticks are still estimates. A settings file created before 0.2.0 keeps `compoundEarlyFirstMs` at 0, which hides the first-person compound tick. Set it to 1340 to use the measured value.

After Draw Point first loads, edit `Data\modsdata\drawpoint_settings.json` with the game closed to adjust timing or match a remapped button. All durations are in milliseconds. Zero disables an early tick. `attackKey` and `profileKey` use [Windows virtual-key codes](https://learn.microsoft.com/en-us/windows/win32/inputdev/virtual-key-codes). The defaults are left mouse button (1) and F9 (120). Set `firstPerson` to 1 to start with first-person timing. Pressing F9 also saves the choice there. On a controller, the right trigger also counts as Attack. Set `attackPad` to 2 if Attack is on the left trigger, or 0 to ignore the controller. F9 has no controller button, so controller players choose the camera profile with `firstPerson`.

## Troubleshooting

Draw Point shows a message under the crosshair when it can't work.

| What you see | What it means |
| --- | --- |
| Nothing, even after F9 | HUD Mod Loader isn't loading Draw Point. Check `DrawPoint.ba2` in the archive list in `Fallout76Custom.ini` and the `DrawPoint` line in `Data\hudmodloader.ini`. |
| `Draw Point: xScal not found`, about 10 seconds after loading in | xScal isn't running. Its `dxgi.dll` goes next to `Fallout76.exe`, and it writes `xscal.log` there when it starts. |
| `Draw Point: xScal can't read keys` | xScal is running but didn't accept Draw Point's keys. Update xScal. |
| `Draw Point: no inventory from xScal` | xScal isn't returning your inventory, so Draw Point can't see your bow. Update xScal (0.5.39 or later) and the Address Library for your game version. |
| F9 names your bow, but no bar appears | Draw Point isn't seeing Attack. Set `attackKey` if you remapped Attack on the mouse or keyboard, or `attackPad` if it's on the left trigger. |
| No bar after a hotkey swap, until you press F9 | Draw Point didn't see the swap. It watches the default favorites keys (1-9, 0, - and =), the favorites wheel and the d-pad, so a remapped favorites key isn't noticed. F9, a menu or holstering and redrawing the bow makes it look again. |
| F9 says `No bow equipped` while you hold a bow | The bow wasn't recognized. Please report it with the bow's name. |

## Performance

xScal returns the whole inventory at once, and reading it can stall the HUD for a moment. Draw Point reads it about half a second after something that can change the weapon: a menu, the favorites wheel, a favorites key, the d-pad, unholstering or loading in. A swap that shows no change is checked once more 2 seconds later. F9 also reads it. Attacking never does, unless the shot log is on.

## Shot log

Set `logShots` to 1 in the settings file to record your bow shots in `Data\modsdata\drawpoint_shots.json`. Draw Point adds the setting with logging off when it creates a new settings file. With an older settings file, add the line `"logShots": 1,` yourself. Each entry records the time, weapon, camera profile, hold time, the time since the previous shot was released and the timing in use. It also records whether an arrow was spent and the targeted enemy's health from the HUD meter for 2.5 seconds after release. The log keeps the latest 300 shots across sessions. Counting arrows reads the inventory around each bow shot, so leave the log off for normal play.

Run `python -I tools\shot_report.py <path to drawpoint_shots.json>` to summarize it. The report shows the fire threshold for each weapon and camera, checks the early tick against it, and lists damage by draw strength. A shot that didn't fire is set aside when it was pressed within 2 seconds of the previous release, because the game may still have been readying the last arrow. Change the window with `--min-gap`. Wait a few seconds between test shots so every miss counts. Other players' damage, damage over time and critical hits also move the health meter, so compare repeated shots on the same target.

## Build

Install Python 3 and JPEXS Free Flash Decompiler. Run `.\build.ps1` to build `dist\DrawPoint.ba2`. Pass `-Ffdec` to use another JPEXS CLI executable or, with Java on PATH, `ffdec.jar`. The skeleton and BA2 helpers are from Price Scout.

## Releases and Nexus Mods

Run `.\package.ps1` after `.\build.ps1` to pack `dist\DrawPoint-<BUILD>.zip`, the file that goes on Nexus Mods. It holds `DrawPoint.ba2` and `DrawPoint_README.txt` (from `packaging\README.txt`, with the install steps and settings for players) at its root, so the archive root is the game's `Data` folder. The version is `DrawPoint.BUILD` in `src\scripts\DrawPoint.as`. `packaging\NEXUS.md` keeps the Nexus Mods page text.

Pushing a `vX.Y.Z` tag (for example with `/release`) runs the Release workflow. It checks that the tag matches `DrawPoint.BUILD`, builds and packages on a Windows runner with a pinned JPEXS, and publishes a GitHub Release with the zip attached, through the shared [jmusick/ci](https://github.com/jmusick/ci) release workflow. Download the zip from the release and upload it to the mod's Files tab on Nexus Mods with the same version.

The CI workflow runs the jmusick/ci baseline (secret scan) and the same build on every push to `main` and every pull request, and keeps the zip as a workflow artifact for 7 days.
