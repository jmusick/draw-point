Draw Point {{VERSION}}
A bow draw bar under the crosshair for Fallout 76.
https://github.com/jmusick/draw-point

While you hold Attack with a bow, a small bar below the crosshair fills. The
amber tick marks the earliest release that fires an arrow, and the bar turns
green at full charge. Release Attack to hide it. Regular and compound bows are
recognized, including Burning Love. Press F9 after changing camera view to
switch between third- and first-person timing; third-person is used at start.

REQUIREMENTS
- HUD Mod Loader (https://www.nexusmods.com/fallout76/mods/3144), which loads
  Draw Point into the HUD
- xScal (https://www.nexusmods.com/fallout76/mods/4183), 0.5.39 or later,
  which Draw Point uses to see the equipped weapon and to save its settings
- The Address Library for your game version
  (https://www.nexusmods.com/fallout76/mods/4298), which xScal needs

INSTALL
1. Install xScal and the Address Library as xScal's page says. xScal's
   dxgi.dll goes in the game folder, next to Fallout76.exe, not in Data.
2. Install HUD Mod Loader as its page says.
3. Copy DrawPoint.ba2 into your Fallout 76 Data folder, for example
   C:\Program Files (x86)\Steam\steamapps\common\Fallout76\Data
4. Open Documents\My Games\Fallout 76\Fallout76Custom.ini (or
   Project76Custom.ini) and add DrawPoint.ba2 to the same archive list as
   HUDModLoader.ba2, before it. Keep the other entries. For example:
     [Archive]
     sResourceArchive2List=OtherMod.ba2, DrawPoint.ba2, HUDModLoader.ba2
5. Open Data\hudmodloader.ini and add this line:
     DrawPoint
6. Restart Fallout 76 and draw a bow.

AFTER A GAME PATCH
xScal needs a new Address Library file for each game version. Until it has
one, Draw Point can't tell which weapon you have equipped. See the xScal page.

UPDATE
Replace DrawPoint.ba2 in the Data folder. Your settings are kept.

UNINSTALL
Delete Data\DrawPoint.ba2 and remove DrawPoint from both ini files. The
settings and shot log are in Data\modsdata\drawpoint_*.json and can be deleted.

TIMING
The bar shows the time since Draw Point saw Attack go down; the game does the
actual drawing. It can run ahead of the animation if the last shot is still
recovering or something interrupts the draw. Defaults:

  Bow        Third-person tick   First-person tick   Full charge
  Regular    670 ms              1,270 ms            1,400 ms
  Compound   760 ms              Off                 2,000 ms

Releasing before the tick cancels the draw. Holding past it adds power until
full charge. The regular-bow ticks are estimates; the third-person compound
tick was measured in game.

SETTINGS
Settings are in Data\modsdata\drawpoint_settings.json, not in an ini file.
Draw Point creates it with the defaults the first time the game loads it. Edit
it with the game closed. Every value is a whole number, and one outside its
range is ignored and the default is used. Times are in milliseconds.

attackKey (1-255, default 1 = left mouse button)
profileKey (1-255, default 120 = F9)
  Windows virtual-key codes. Change attackKey if you remapped Attack. Mouse and
  keyboard buttons only.

firstPerson (0 or 1, default 0)
  1 starts with first-person timing. F9 switches for the current session.

bowFullMs (100-10000, default 1400)
compoundFullMs (100-10000, default 2000)
  When the bar turns green, for regular and compound bows.

bowEarlyThirdMs (0-10000, default 670)
bowEarlyFirstMs (0-10000, default 1270)
compoundEarlyThirdMs (0-10000, default 760)
compoundEarlyFirstMs (0-10000, default 0)
  Where the amber tick goes, per bow and camera. 0 hides the tick.

logShots (0 or 1, default 0)
  1 records your bow shots in Data\modsdata\drawpoint_shots.json: hold time,
  timing in use, whether an arrow was spent and the target's health afterward.
  It keeps the latest 300 shots. tools\shot_report.py in the GitHub repository
  summarizes it.

More detail: https://github.com/jmusick/draw-point#timing-and-controls
