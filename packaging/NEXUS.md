# Nexus Mods listing

The text for the Draw Point page, https://www.nexusmods.com/fallout76/mods/4619. Keep it in step with
`packaging/README.txt` and the README when the install steps, timings or settings change.

## Mod name

Draw Point - Bow Draw Bar

## Category

User Interface

## Short description (350 characters at most)

Adds a small draw bar under the crosshair while you hold a bow. An amber tick marks the earliest release that fires an arrow and the bar turns green at full charge. Separate first- and third-person timings (F9 to switch), all adjustable. Requires HUD Mod Loader and xScal.

## Requirements

- HUD Mod Loader, https://www.nexusmods.com/fallout76/mods/3144: loads Draw Point into the HUD
- xScal, https://www.nexusmods.com/fallout76/mods/4183: the equipped weapon and saving settings
- Address Library, https://www.nexusmods.com/fallout76/mods/4298: needed by xScal

## Tags

User Interface, Combat, English

## Description (BBCode)

```bbcode
[size=4][b]Draw Point[/b][/size]
A small bow draw bar under the crosshair, so you know when to let go.

[size=3][b]Features[/b][/size]
[list]
[*]While you hold Attack with a bow, a bar below the crosshair fills. Release Attack and it hides.
[*]An amber tick marks the earliest release that fires an arrow. Let go before it and the draw is cancelled.
[*]The bar turns green at full charge.
[*]Recognizes regular and compound bows, including Burning Love.
[*]Separate third- and first-person timings. Press [b]F9[/b] after changing camera view to switch. Your choice is saved; third-person is the default.
[/list]

[size=3][b]Timing[/b][/size]
The bar shows the time since Draw Point saw Attack go down; the game does the actual drawing. It can run ahead of the animation if your last shot is still recovering or something interrupts the draw.

[code]
Bow        Third-person tick   First-person tick   Full charge
Regular    670 ms              1,270 ms            1,400 ms
Compound   760 ms              1,340 ms            2,000 ms
[/code]

Full-charge times come from the game's bow records. Both compound ticks were measured in game with Burning Love; the regular-bow ticks are estimates for now. If your settings file is from an earlier version, set compoundEarlyFirstMs to 1340 to get the first-person compound tick.

[size=3][b]Settings[/b][/size]
Settings are in [i]Data\modsdata\drawpoint_settings.json[/i], not in an ini file. Draw Point creates the file with the defaults the first time the game loads it. Edit it with the game closed. Every value is a whole number; one outside its range is ignored and the default is used. Times are in milliseconds.
[list]
[*][b]attackKey[/b] (default 1, left mouse button) and [b]profileKey[/b] (default 120, F9): [url=https://learn.microsoft.com/en-us/windows/win32/inputdev/virtual-key-codes]Windows virtual-key codes[/url]. Change attackKey if you remapped Attack. Mouse and keyboard buttons only.
[*][b]attackPad[/b] (default 1, right trigger): the controller trigger that counts as Attack. 2 is the left trigger, 0 ignores the controller. F9 has no controller button, so controller players pick the camera profile with firstPerson.
[*][b]firstPerson[/b] (0 or 1, default 0): 1 starts with first-person timing. Pressing F9 saves your choice here.
[*][b]bowFullMs[/b] (default 1400) and [b]compoundFullMs[/b] (default 2000): when the bar turns green.
[*][b]bowEarlyThirdMs[/b], [b]bowEarlyFirstMs[/b], [b]compoundEarlyThirdMs[/b], [b]compoundEarlyFirstMs[/b] (defaults 670, 1270, 760, 1340): where the amber tick goes. 0 hides it.
[*][b]logShots[/b] (0 or 1, default 0): 1 records your bow shots in [i]drawpoint_shots.json[/i] (hold time, timing, whether an arrow was spent and the target's health afterward), for checking the timings. The latest 300 shots are kept. Leave it off for normal play, since it can cause stutter.
[/list]

[size=3][b]Requirements[/b][/size]
[list]
[*][url=https://www.nexusmods.com/fallout76/mods/3144]HUD Mod Loader[/url], which loads Draw Point into the HUD
[*][url=https://www.nexusmods.com/fallout76/mods/4183]xScal[/url] 0.5.39 or later, to see the equipped weapon and save settings
[*][url=https://www.nexusmods.com/fallout76/mods/4298]Address Library[/url] for your game version, which xScal needs
[/list]

[size=3][b]Installation[/b][/size]
[list=1]
[*]Install xScal and the Address Library as xScal's page says. Its [i]dxgi.dll[/i] goes in the game folder, next to [i]Fallout76.exe[/i], not in Data.
[*]Install HUD Mod Loader as its page says.
[*]Copy [i]DrawPoint.ba2[/i] into your [i]Fallout76\Data[/i] folder.
[*]In [i]Documents\My Games\Fallout 76\Fallout76Custom.ini[/i], add [i]DrawPoint.ba2[/i] to the same archive list as [i]HUDModLoader.ba2[/i], before it:
[code]
[Archive]
sResourceArchive2List=OtherMod.ba2, DrawPoint.ba2, HUDModLoader.ba2
[/code]
[*]Add a line with [i]DrawPoint[/i] to [i]Data\hudmodloader.ini[/i].
[*]Restart the game and draw a bow.
[/list]

[size=3][b]Troubleshooting[/b][/size]
Draw Point shows a message under the crosshair when it can't work. Pressing [b]F9[/b] also names the bow it sees.
[list]
[*][b]Nothing at all, even after F9:[/b] HUD Mod Loader isn't loading Draw Point. Check the archive list in [i]Fallout76Custom.ini[/i] and the DrawPoint line in [i]Data\hudmodloader.ini[/i].
[*][b]"xScal not found"[/b] (about 10 seconds after loading in): xScal isn't running. Its [i]dxgi.dll[/i] goes next to [i]Fallout76.exe[/i], and it writes [i]xscal.log[/i] there when it starts.
[*][b]"xScal can't read keys":[/b] xScal is running but didn't accept Draw Point's keys. Update xScal.
[*][b]"no inventory from xScal":[/b] Draw Point can't see your bow. Update xScal and the Address Library for your game version.
[*][b]F9 names your bow, but no bar appears:[/b] Draw Point isn't seeing Attack. Set attackKey if you remapped Attack on the mouse or keyboard, or attackPad if it's on the left trigger.
[*][b]No bar after a hotkey swap, until you press F9:[/b] Draw Point watches the default favorites keys (1-9, 0, - and =), the favorites wheel and the d-pad. If you remapped a favorites key, press F9 or holster and redraw the bow after swapping to it.
[*][b]F9 says "No bow equipped" while you hold a bow:[/b] the bow wasn't recognized. Please report it in the Bugs tab with the bow's name.
[/list]

[size=3][b]After a game patch[/b][/size]
xScal needs a new Address Library file for each game version. Until it has one, Draw Point can't tell which weapon you have equipped.

[size=3][b]Uninstalling[/b][/size]
Delete [i]Data\DrawPoint.ba2[/i] and remove DrawPoint from both ini files. The settings and shot log in [i]Data\modsdata\drawpoint_*.json[/i] can be deleted too.

[size=3][b]Source[/b][/size]
[url=https://github.com/jmusick/draw-point]github.com/jmusick/draw-point[/url]. Bug reports and timing measurements are welcome there or in the Bugs tab.
```
