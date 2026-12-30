Draw Point {{VERSION}}
A bow draw bar under the crosshair for Fallout 76.
https://github.com/jmusick/draw-point

While you hold Attack with a bow, a small bar below the crosshair fills. The
amber tick marks the earliest release that fires an arrow, and the bar turns
green at full charge. Release Attack to hide it. Regular and compound bows are
recognized, including Burning Love. Press F9 after changing camera view to
switch between third- and first-person timing. The choice is saved for next
time; third-person is the default. The F9 message also names the bow Draw
Point sees.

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
4. Open Documents\My Games\Fallout 76\Fallout76Custom.ini and add
   DrawPoint.ba2 to the same archive list as HUDModLoader.ba2, before it.
   Keep the other entries. For example:
     [Archive]
     sResourceArchive2List=OtherMod.ba2, DrawPoint.ba2, HUDModLoader.ba2
5. Open Data\hudmodloader.ini and add this line:
     DrawPoint
6. Restart Fallout 76 and draw a bow.

TROUBLESHOOTING
Draw Point shows a message under the crosshair when it can't work.

Nothing at all, even after pressing F9
  HUD Mod Loader isn't loading Draw Point. Check install steps 4 and 5.
"Draw Point: xScal not found" (about 10 seconds after loading in)
  xScal isn't running. Its dxgi.dll goes next to Fallout76.exe, and it
  writes xscal.log there when it starts.
"Draw Point: xScal can't read keys"
  xScal is running but didn't accept Draw Point's keys. Update xScal.
"Draw Point: no inventory from xScal"
  xScal isn't returning your inventory, so Draw Point can't see your bow.
  Update xScal and the Address Library for your game version.
F9 names your bow, but no bar appears
  Draw Point isn't seeing Attack. Set attackKey below if you remapped
  Attack on the mouse or keyboard, or attackPad if it's on the left trigger.
No bar after a hotkey swap, until you press F9
  Draw Point watches the default favorites keys (1-9, 0, - and =), the
  favorites wheel and the d-pad. If you remapped a favorites key, press F9 or
  holster and redraw the bow after swapping to it.
F9 says "No bow equipped" while you hold a bow
  The bow wasn't recognized. Please report it with the bow's name.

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
  Compound   760 ms              1,340 ms            2,000 ms

Releasing before the tick cancels the draw. Holding past it adds power until
full charge. The regular-bow ticks are estimates; both compound ticks were
measured in game. A settings file from an earlier version keeps
compoundEarlyFirstMs at 0; set it to 1340 for the first-person compound tick.

SETTINGS
Settings are in Data\modsdata\drawpoint_settings.json, not in an ini file.
Draw Point creates it with the defaults the first time the game loads it. Edit
it with the game closed. Every value is a whole number, and one outside its
range is ignored and the default is used. Times are in milliseconds.

attackKey (1-255, default 1 = left mouse button)
profileKey (1-255, default 120 = F9)
  Windows virtual-key codes. Change attackKey if you remapped Attack. Mouse and
  keyboard buttons only; see attackPad for controllers.

attackPad (0-2, default 1 = right trigger)
  The controller trigger that counts as Attack. 2 is the left trigger, and 0
  ignores the controller. F9 has no controller button, so controller players
  pick the camera profile with firstPerson.

firstPerson (0 or 1, default 0)
  1 starts with first-person timing. Pressing F9 saves your choice here.

bowFullMs (100-10000, default 1400)
compoundFullMs (100-10000, default 2000)
  When the bar turns green, for regular and compound bows.

bowEarlyThirdMs (0-10000, default 670)
bowEarlyFirstMs (0-10000, default 1270)
compoundEarlyThirdMs (0-10000, default 760)
compoundEarlyFirstMs (0-10000, default 1340)
  Where the amber tick goes, per bow and camera. 0 hides the tick.

logShots (0 or 1, default 0)
  1 records your bow shots in Data\modsdata\drawpoint_shots.json: hold time,
  timing in use, whether an arrow was spent and the target's health afterward.
  It keeps the latest 300 shots. Leave it off for normal play: it reads your
  inventory around each bow shot, which can cause stutter. tools\shot_report.py in the GitHub repository
  summarizes it.

More detail: https://github.com/jmusick/draw-point#timing-and-controls
