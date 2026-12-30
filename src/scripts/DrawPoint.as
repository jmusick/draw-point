package
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.display.Shape;
   import flash.filters.GlowFilter;
   import flash.events.Event;
   import flash.text.AntiAliasType;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.getDefinitionByName;
   import flash.utils.getQualifiedClassName;
   import flash.utils.getTimer;

   public class DrawPoint extends MovieClip
   {
      // The release version. package.ps1 names the zip after it, and the Release workflow
      // requires a pushed vX.Y.Z tag to match it.
      public static const BUILD:String = "0.2.2";
      private static const SETTINGS_STORE:String = "drawpoint_settings";
      private static const SHOT_STORE:String = "drawpoint_shots";
      private static const SHOT_LIMIT:int = 300;
      private static const SHOT_WATCH_MS:int = 2500;
      private static const AMMO_CHECK_MS:int = 1200;
      private static const HUD_MODE:String = "HUDModeData";
      private static const RIGHT_METERS:String = "HUDRightMetersData";
      private static const BOW_GRIP:uint = 0x00013CEA;
      private static const COMPOUND_BOW:uint = 0x0010DC2E;
      private static const BOW_TYPE:uint = 0x0017F4FB;
      private static const ITEMS_KEY:String = '"items":[';
      private static const EQUIP_KEY:String = '"equipState":';
      private static const KEYWORDS_KEY:String = '"keywords":[';
      private static const HANDLE_KEY:String = '"handle":';
      private static const WHEEL_STATUS:String = "RadialMenuStatus";
      // Game.GetInventory blocks the HUD while xScal writes out the whole inventory, so it is never
      // read because of an attack press. It is read once shortly after something that can change
      // the weapon: a menu, the favorites wheel, a favorites hotkey, the d-pad or unholstering.
      private static const SETTLE_MS:int = 500;
      // A swap can still be waiting on an animation or the server at the first read, so a swap that
      // shows no change is read once more.
      private static const SWAP_CONFIRM_MS:int = 2000;
      private static const FAILED_RETRY_MS:int = 2000;
      private static const FAILED_RETRY_SLOW_MS:int = 15000;
      // HUD modes that hide the bar but can't change the weapon. Scoped weapons and VATS go through
      // them between shots.
      private static const SAME_WEAPON_MODES:Array = ["DefaultScopeMenu", "CameraScopeMenu", "VATSPlayback", "AutoVanity"];
      // The game's favorites hotkeys, as virtual-key codes: 1-9, 0, - and =.
      private static const SWAP_KEYS:Array = [49, 50, 51, 52, 53, 54, 55, 56, 57, 48, 189, 187];
      // The d-pad's four bits in XInput's button mask.
      private static const PAD_DPAD_MASK:int = 15;
      // XInput's own trigger dead zone (XINPUT_GAMEPAD_TRIGGER_THRESHOLD), on its 0-255 scale.
      private static const PAD_TRIGGER_THRESHOLD:int = 30;
      private static const PROFILE_NOTICE_MS:int = 2200;
      // Problems are shown once per HUD session, so a missing requirement doesn't go unnoticed.
      private static const CONNECT_WARN_MS:int = 10000;
      private static const WARNING_NOTICE_MS:int = 6000;
      private static const INVENTORY_FAILURE_LIMIT:int = 3;
      private static const BAR_WIDTH:int = 132;
      private static const BAR_HEIGHT:int = 6;
      private static const BAR_Y:int = 587;

      public var isReloadable:Boolean = false;

      private var settings:Object = {
         attackKey: 1,
         attackPad: 1,
         profileKey: 120,
         firstPerson: 0,
         bowFullMs: 1400,
         compoundFullMs: 2000,
         bowEarlyThirdMs: 670,
         bowEarlyFirstMs: 1270,
         compoundEarlyThirdMs: 760,
         compoundEarlyFirstMs: 1340,
         logShots: 0
      };

      private var gameHUD:Object;
      private var dataManager:Object;
      private var codeObject:Object;
      private var bar:Shape = new Shape();
      private var notice:TextField = new TextField();
      private var noticeFormat:TextFormat = new TextFormat("$MAIN_Font_Bold", 18, 0xF4EDD8, true, null, null, null, null, "center");
      private var hudMode:String = "";
      private var sheathed:Boolean;
      private var firstPerson:Boolean;
      private var attackWasDown:Boolean = true;
      private var profileWasDown:Boolean = true;
      private var nextConnect:int;
      private var noticeUntil:int;
      private var bowHandle:Number;
      private var bowType:int;
      // When to read the inventory next (-1 for not at all), and whether to read it a second time
      // if the first read shows the same weapon.
      private var checkAt:int = -1;
      private var confirmSwap:Boolean;
      private var lastChangeAt:int;
      private var menuSeen:Boolean;
      private var wheelShown:Boolean;
      private var swapWasDown:Boolean = true;
      private var padAttack:Boolean;
      private var padDpad:Boolean;
      // When the current Attack press began, so a bow found during it still gets its bar.
      private var pressAt:int = -1;
      private var drawStart:int = -1;
      private var earlyMs:int;
      private var fullMs:int;
      private var lastBarWidth:int = -1;
      private var lastEarlyReached:Boolean;
      private var bowName:String = "";
      private var shotLines:Array;
      private var shotSession:String;
      private var shot:Object;
      private var enemyMeter:Object;
      private var nextMeterSearch:int;
      private var lastFrameAt:int;
      // When the last logged shot was released. A press soon after it can wait on the previous
      // arrow, so its hold overstates the draw; the report sets such misses aside.
      private var lastReleaseAt:int = -1;
      private var playingSince:int = -1;
      private var connectProblem:String = "xScal not found";
      private var connectWarned:Boolean;
      private var inventoryFailures:int;
      private var inventoryWarned:Boolean;

      public function DrawPoint()
      {
         mouseEnabled = false;
         mouseChildren = false;
         bar.x = 960;
         bar.y = BAR_Y;
         bar.visible = false;
         addChild(bar);

         // The HUD only draws its own fonts as embedded fonts; without embedFonts the text comes
         // out as unreadable symbols. The glow keeps it readable over bright scenes.
         notice.embedFonts = true;
         notice.antiAliasType = AntiAliasType.ADVANCED;
         notice.defaultTextFormat = noticeFormat;
         notice.filters = [new GlowFilter(0, 1, 3, 3, 2)];
         notice.x = 700;
         notice.y = BAR_Y + 12;
         notice.width = 520;
         notice.height = 50;
         notice.multiline = true;
         notice.selectable = false;
         notice.visible = false;
         addChild(notice);

         addEventListener(Event.ADDED_TO_STAGE, onAddedToStage);
         addEventListener(Event.REMOVED_FROM_STAGE, onRemovedFromStage);
      }

      private function onAddedToStage(event:Event):void
      {
         gameHUD = stage.getChildAt(0);
         if (getQualifiedClassName(gameHUD) != "HUDMenu")
         {
            return;
         }

         dataManager = getDefinitionByName("Shared.AS3.Data.BSUIDataManager");
         dataManager.Subscribe(HUD_MODE, onHUDMode);
         dataManager.Subscribe(RIGHT_METERS, onRightMeters);
         dataManager.Subscribe(WHEEL_STATUS, onWheelStatus);
         onHUDMode(dataManager.GetDataFromClient(HUD_MODE));
         onRightMeters(dataManager.GetDataFromClient(RIGHT_METERS));
         addEventListener(Event.ENTER_FRAME, onFrame);
      }

      private function onRemovedFromStage(event:Event):void
      {
         removeEventListener(Event.ENTER_FRAME, onFrame);
         if (dataManager != null)
         {
            dataManager.Unsubscribe(HUD_MODE, onHUDMode);
            dataManager.Unsubscribe(RIGHT_METERS, onRightMeters);
            dataManager.Unsubscribe(WHEEL_STATUS, onWheelStatus);
         }
         // xScal key registrations are process-wide and may be shared with other widgets.
         gameHUD = null;
         dataManager = null;
         codeObject = null;
         checkAt = -1;
         confirmSwap = false;
         menuSeen = false;
         wheelShown = false;
         resetDraw();
         notice.visible = false;
         noticeUntil = 0;
         playingSince = -1;
         connectWarned = false;
         inventoryFailures = 0;
         inventoryWarned = false;
      }

      private function onHUDMode(event:Object):void
      {
         hudMode = event != null && event.data != null ? String(event.data.hudMode) : "";
         if (!playing())
         {
            resetDraw();
            noticeUntil = 0;
            notice.visible = false;
            menuSeen = menuSeen || SAME_WEAPON_MODES.indexOf(hudMode) < 0;
         }
         else if (menuSeen)
         {
            menuSeen = false;
            weaponMayChange(false);
         }
      }

      private function onWheelStatus(event:Object):void
      {
         var showing:Boolean = event != null && event.data != null && event.data.isShowing == true;
         if (wheelShown && !showing)
         {
            weaponMayChange(true);
         }
         wheelShown = showing;
      }

      private function weaponMayChange(swap:Boolean):void
      {
         lastChangeAt = getTimer();
         checkAt = lastChangeAt + SETTLE_MS;
         confirmSwap = confirmSwap || swap;
      }

      private function onRightMeters(event:Object):void
      {
         var wasSheathed:Boolean = sheathed;
         sheathed = event != null && event.data != null && event.data.currentWeaponSheathed == true;
         if (sheathed)
         {
            resetDraw();
         }
         else if (wasSheathed)
         {
            weaponMayChange(false);
         }
      }

      private function playing():Boolean
      {
         return hudMode == "All" || hudMode == "IronSights" || hudMode == "VATS" || hudMode == "ActivateTypeMode";
      }

      private function connect(now:int):Boolean
      {
         if (now < nextConnect)
         {
            return false;
         }
         nextConnect = now + 500;
         var candidate:Object = "__SFCodeObj" in gameHUD ? gameHUD.__SFCodeObj : null;
         if (candidate == null || !("modStorage" in candidate) || candidate.modStorage == null)
         {
            connectProblem = "xScal not found";
            return false;
         }
         readSettings(candidate);
         if (candidate.call("Input.RegisterKey", uint(settings.attackKey)) != true ||
             candidate.call("Input.RegisterKey", uint(settings.profileKey)) != true)
         {
            connectProblem = "xScal can't read keys";
            return false;
         }
         for each (var key:int in SWAP_KEYS)
         {
            candidate.call("Input.RegisterKey", uint(key));
         }
         readPad(candidate);
         attackWasDown = candidate.call("Input.IsKeyPressed", uint(settings.attackKey)) == true || padAttack;
         swapWasDown = true;
         profileWasDown = candidate.call("Input.IsKeyPressed", uint(settings.profileKey)) == true;
         firstPerson = settings.firstPerson == 1;
         codeObject = candidate;
         weaponMayChange(false);
         // Clears a connection warning that is still showing.
         noticeUntil = 0;
         if (settings.logShots == 1 && shotLines == null)
         {
            loadShotLog();
         }
         return true;
      }

      private function onFrame(event:Event):void
      {
         var now:int = getTimer();
         if (codeObject == null && !connect(now))
         {
            warnUnconnected(now);
            return;
         }

         readPad(codeObject);
         var attackDown:Boolean = codeObject.call("Input.IsKeyPressed", uint(settings.attackKey)) == true || padAttack;
         var attackPressed:Boolean = attackDown && !attackWasDown;
         attackWasDown = attackDown;
         var profileDown:Boolean = codeObject.call("Input.IsKeyPressed", uint(settings.profileKey)) == true;
         var profilePressed:Boolean = profileDown && !profileWasDown;
         profileWasDown = profileDown;
         var swapDown:Boolean = padDpad || swapKeyDown();
         if (swapDown && !swapWasDown)
         {
            weaponMayChange(true);
         }
         swapWasDown = swapDown;

         if (!playing())
         {
            return;
         }

         if (profilePressed)
         {
            firstPerson = !firstPerson;
            saveProfile();
            resetDraw();
            // The second line tells a player whether their bow was recognized.
            refreshBow();
            showNotice((firstPerson ? "First-person timing" : "Third-person timing") + "\n" + bowStatus(), PROFILE_NOTICE_MS, now);
         }
         notice.visible = now < noticeUntil;

         if (sheathed)
         {
            return;
         }
         if (attackPressed)
         {
            pressAt = now;
         }
         if (checkAt >= 0 && now >= checkAt)
         {
            checkWeapon(now, attackDown);
         }
         if (shotLines != null)
         {
            logShot(now, attackDown, attackPressed);
         }
         if (!attackDown)
         {
            resetDraw();
            return;
         }
         if (attackPressed && bowType != 0)
         {
            startDraw(now);
         }
         if (drawStart >= 0)
         {
            renderBar(now - drawStart);
         }
      }

      private function checkWeapon(now:int, attackDown:Boolean):void
      {
         var press:int = pressAt;
         var handle:Number = bowHandle;
         var type:int = bowType;
         checkAt = -1;
         if (!refreshBow())
         {
            checkAt = now + (inventoryFailures < INVENTORY_FAILURE_LIMIT ? FAILED_RETRY_MS : FAILED_RETRY_SLOW_MS);
            return;
         }
         if (confirmSwap && handle == bowHandle && type == bowType)
         {
            checkAt = now + SWAP_CONFIRM_MS;
         }
         confirmSwap = false;
         // Attack was pressed after the swap but before this read found the bow.
         if (attackDown && drawStart < 0 && bowType != 0 && press >= lastChangeAt)
         {
            pressAt = press;
            startDraw(press);
         }
      }

      private function swapKeyDown():Boolean
      {
         for each (var key:int in SWAP_KEYS)
         {
            if (codeObject.call("Input.IsKeyPressed", uint(key)) == true)
            {
               return true;
            }
         }
         return false;
      }

      // Attack on a controller is a trigger: the right one by default, the left with attackPad 2.
      // The d-pad picks favorites. xScal reports the pad as JSON text such as
      // {"connected":true,"lt":0,"rt":255,...,"buttons":0}.
      private function readPad(source:Object):void
      {
         padAttack = false;
         padDpad = false;
         if (settings.attackPad == 0)
         {
            return;
         }
         var reply:* = source.call("Input.PollGamepad");
         var trigger:String = settings.attackPad == 2 ? "lt" : "rt";
         if (reply is String)
         {
            var text:String = reply as String;
            if (text.indexOf('"connected":true') >= 0)
            {
               padAttack = padNumber(text, trigger) >= PAD_TRIGGER_THRESHOLD;
               padDpad = (padNumber(text, "buttons") & PAD_DPAD_MASK) != 0;
            }
         }
         else if (reply != null && reply.connected == true)
         {
            padAttack = int(reply[trigger]) >= PAD_TRIGGER_THRESHOLD;
            padDpad = (int(reply.buttons) & PAD_DPAD_MASK) != 0;
         }
      }

      private static function padNumber(text:String, field:String):int
      {
         var key:String = '"' + field + '":';
         var at:int = text.indexOf(key);
         // parseInt stops at the comma or brace after the number.
         return at < 0 ? 0 : int(parseInt(text.substr(at + key.length, 8), 10));
      }

      // Without xScal, Draw Point can't read keys or the inventory, so it says so once the player
      // has been in the world for a while.
      private function warnUnconnected(now:int):void
      {
         if (!playing())
         {
            notice.visible = false;
            return;
         }
         if (playingSince < 0)
         {
            playingSince = now;
         }
         if (!connectWarned && now - playingSince >= CONNECT_WARN_MS)
         {
            connectWarned = true;
            showNotice("Draw Point: " + connectProblem, WARNING_NOTICE_MS, now);
         }
         notice.visible = now < noticeUntil;
      }

      private function showNotice(text:String, ms:int, now:int):void
      {
         notice.text = text;
         // Scaleform can drop the default format when the text changes, so it is set again.
         notice.setTextFormat(noticeFormat);
         noticeUntil = now + ms;
         notice.visible = true;
      }

      private function bowStatus():String
      {
         if (bowType != 0)
         {
            return bowName != "" ? bowName : (bowType == 2 ? "Compound bow" : "Bow");
         }
         return inventoryFailures > 0 ? "No inventory from xScal" : "No bow equipped";
      }

      // A few unusable replies in a row mean xScal's inventory provider isn't answering.
      private function inventoryFailed():void
      {
         inventoryFailures++;
         if (!inventoryWarned && inventoryFailures >= INVENTORY_FAILURE_LIMIT)
         {
            inventoryWarned = true;
            showNotice("Draw Point: no inventory from xScal", WARNING_NOTICE_MS, getTimer());
         }
      }

      // Returns false when xScal gave no usable inventory; the last known weapon is kept then.
      private function refreshBow():Boolean
      {
         // xScal 0.5.39 cannot return the inventory as an AS3 object (Game.GetAS3Object fails to
         // dispatch), so Game.GetInventory's JSON text is read instead. A full parse of the
         // roughly 90 KB reply takes over a second in the game's Scaleform runtime, so this scans
         // the text with native indexOf and reads only the keyword arrays of equipped items.
         var reply:* = codeObject.call("Game.GetInventory");
         var text:String = reply as String;
         if (text == null || text.indexOf(ITEMS_KEY) < 0)
         {
            // A pending or error reply keeps the last known weapon until the provider is ready.
            inventoryFailed();
            return false;
         }
         inventoryFailures = 0;

         var handle:Number = 0;
         var type:int = 0;
         var previous:int = 0;
         var at:int = text.indexOf(EQUIP_KEY);
         while (at >= 0)
         {
            var next:int = text.indexOf(EQUIP_KEY, at + EQUIP_KEY.length);
            // Each item has one equipState, so its keywords lie before the next item's equipState.
            if (text.charAt(at + EQUIP_KEY.length) != "0")
            {
               var list:int = text.indexOf(KEYWORDS_KEY, at);
               if (list >= 0 && (next < 0 || list < next))
               {
                  var close:int = text.indexOf("]", list);
                  var ids:Array = text.substring(list + KEYWORDS_KEY.length, close).split(",");
                  var bowTyped:Boolean = false;
                  var bowGrip:Boolean = false;
                  var compound:Boolean = false;
                  for each (var entry:String in ids)
                  {
                     var id:uint = uint(Number(entry));
                     bowTyped = bowTyped || id == BOW_TYPE;
                     bowGrip = bowGrip || id == BOW_GRIP;
                     compound = compound || id == COMPOUND_BOW;
                  }
                  // Crossbows share the weapon-type keyword but use a different grip.
                  if (bowTyped && bowGrip)
                  {
                     // xScal writes an item's handle before its equipState.
                     var handleAt:int = text.lastIndexOf(HANDLE_KEY, at);
                     handle = handleAt > previous ? Number(text.substring(handleAt + HANDLE_KEY.length, text.indexOf(",", handleAt))) : 1;
                     type = compound ? 2 : 1;
                     var nameAt:int = text.lastIndexOf('"name":"', at);
                     bowName = nameAt > previous ? text.substring(nameAt + 8, text.indexOf('",', nameAt + 8)) : "";
                     break;
                  }
               }
            }
            previous = at;
            at = next;
         }

         if (handle != bowHandle || type != bowType)
         {
            resetDraw();
            bowHandle = handle;
            bowType = type;
         }
         return true;
      }

      // Optional shot log (logShots = 1) for checking the timing defaults against real play. Each bow
      // press records the hold time, whether an arrow left the bow, and the targeted enemy's health.
      private function loadShotLog():void
      {
         shotLines = [];
         var stored:* = codeObject.modStorage.load(SHOT_STORE);
         if (stored is String)
         {
            // One shot per line keeps old entries reusable without parsing them. The file's first
            // line, {"shots":[, also starts with a brace; keeping it made every later save invalid
            // JSON, which xScal refuses to write.
            for each (var line:String in String(stored).split("\n"))
            {
               if (line.charAt(0) == "{" && line.indexOf('{"shots"') != 0)
               {
                  shotLines.push(line.charAt(line.length - 1) == "," ? line.substr(0, line.length - 1) : line);
               }
            }
         }
         shotSession = clockTime();
      }

      private function logShot(now:int, attackDown:Boolean, attackPressed:Boolean):void
      {
         var frameMs:int = lastFrameAt > 0 ? now - lastFrameAt : 0;
         lastFrameAt = now;
         if (enemyMeter == null && now >= nextMeterSearch)
         {
            nextMeterSearch = now + 2000;
            enemyMeter = findMeter(gameHUD as DisplayObjectContainer, 0);
         }

         if (shot != null && shot.holdMs == null)
         {
            if (attackDown)
            {
               shot.frames++;
               shot.frameTotal += frameMs;
               shot.slowestFrameMs = Math.max(shot.slowestFrameMs, frameMs);
               return;
            }
            shot.holdMs = now - shot.pressAt;
            shot.releaseAt = now;
            lastReleaseAt = now;
            shot.avgFrameMs = Math.round(shot.frameTotal / Math.max(1, shot.frames));
            shot.target = enemyName();
            shot.healthAtRelease = enemyHealth();
            shot.healthChanges = [];
            shot.lastHealth = shot.healthAtRelease;
            return;
         }
         if (shot != null)
         {
            var since:int = now - shot.releaseAt;
            var health:Number = enemyHealth();
            if (health != shot.lastHealth)
            {
               shot.healthChanges.push([since, health]);
               shot.lastHealth = health;
            }
            if (shot.ammoAfter == null && since >= AMMO_CHECK_MS)
            {
               shot.ammoAfter = equippedCounts();
            }
            if (since >= SHOT_WATCH_MS || attackPressed)
            {
               finishShot();
            }
         }
         if (attackPressed && bowType != 0)
         {
            shot = {
               session: shotSession, at: clockTime(), weapon: bowName, bow: bowType == 2 ? "compound" : "regular",
               firstPerson: firstPerson, sinceReleaseMs: lastReleaseAt >= 0 ? now - lastReleaseAt : null,
               pressAt: now, frames: 0, frameTotal: 0,
               slowestFrameMs: 0, healthAtPress: enemyHealth(), ammoBefore: equippedCounts()
            };
         }
      }

      private function finishShot():void
      {
         var after:Object = shot.ammoAfter != null ? shot.ammoAfter : equippedCounts();
         var spent:Object = {};
         var fired:Boolean = false;
         for (var name:String in shot.ammoBefore)
         {
            var change:Number = Number(shot.ammoBefore[name]) - Number(name in after ? after[name] : 0);
            if (change != 0)
            {
               spent[name] = change;
               fired = fired || change > 0;
            }
         }
         shot.ammoSpent = spent;
         shot.fired = fired;
         if (shot.healthAtRelease < 0 && shot.healthChanges.length == 0)
         {
            delete shot.healthChanges;
         }
         for each (var field:String in ["pressAt", "releaseAt", "frames", "frameTotal", "lastHealth", "ammoBefore", "ammoAfter"])
         {
            delete shot[field];
         }
         shotLines.push(encode(shot));
         shot = null;
         if (shotLines.length > SHOT_LIMIT)
         {
            shotLines.splice(0, shotLines.length - SHOT_LIMIT);
         }
         codeObject.modStorage.save(SHOT_STORE, "{\"shots\":[\n" + shotLines.join(",\n") + "\n]}\n");
      }

      private function findMeter(node:DisplayObjectContainer, depth:int):Object
      {
         if (node == null || depth > 12)
         {
            return null;
         }
         for (var i:int = 0; i < node.numChildren; i++)
         {
            var child:DisplayObject = node.getChildAt(i);
            if (getQualifiedClassName(child) == "EnemyHealthMeter")
            {
               return child;
            }
            var found:Object = findMeter(child as DisplayObjectContainer, depth + 1);
            if (found != null)
            {
               return found;
            }
         }
         return null;
      }

      // The HUD's enemy meter shows one of three bars by target disposition; hostile targets use
      // MeterBarEnemy_mc. Returns the shown bar's health percentage, or -1 with no target shown.
      private function enemyHealth():Number
      {
         try
         {
            if (enemyMeter != null && enemyMeter.visible && enemyMeter.alpha > 0)
            {
               for each (var path:String in ["MeterBarEnemy_mc", "MeterBarFriendly_mc", "MeterBar_mc"])
               {
                  var meterBar:Object = enemyMeter[path];
                  if (meterBar != null && meterBar.visible)
                  {
                     return Math.round(Number(meterBar.Percent) * 1000) / 10;
                  }
               }
            }
         }
         catch (error:Error)
         {
         }
         return -1;
      }

      private function enemyName():String
      {
         try
         {
            if (enemyMeter.visible && enemyMeter.alpha > 0)
            {
               return String(enemyMeter.DisplayText_mc.DisplayText_tf.text);
            }
         }
         catch (error:Error)
         {
         }
         return "";
      }

      private function equippedCounts():Object
      {
         var counts:Object = {};
         var reply:* = codeObject.call("Game.GetInventory");
         if (!(reply is String))
         {
            return counts;
         }
         var text:String = reply as String;
         var previous:int = 0;
         var at:int = text.indexOf(EQUIP_KEY);
         while (at >= 0)
         {
            if (text.charAt(at + EQUIP_KEY.length) != "0")
            {
               var nameAt:int = text.lastIndexOf('"name":"', at);
               var countAt:int = text.lastIndexOf('"count":', at);
               if (nameAt > previous && countAt > previous)
               {
                  counts[text.substring(nameAt + 8, text.indexOf('",', nameAt + 8))] =
                     Number(text.substring(countAt + 8, text.indexOf(",", countAt)));
               }
            }
            previous = at;
            at = text.indexOf(EQUIP_KEY, at + EQUIP_KEY.length);
         }
         return counts;
      }

      private static function clockTime():String
      {
         var date:Date = new Date();
         return date.fullYear + "-" + pad(date.month + 1) + "-" + pad(date.date) + " " +
            pad(date.hours) + ":" + pad(date.minutes) + ":" + pad(date.seconds);
      }

      private static function pad(value:int):String
      {
         return value < 10 ? "0" + value : String(value);
      }

      private static function encode(value:*):String
      {
         if (value == null) return "null";
         if (value is Boolean) return value ? "true" : "false";
         if (value is Number) return isFinite(value) ? String(value) : "null";
         if (value is String)
         {
            var text:String = value as String;
            var out:String = "\"";
            for (var i:int = 0; i < text.length; i++)
            {
               var c:String = text.charAt(i);
               out += c == "\"" || c == "\\" ? "\\" + c : (text.charCodeAt(i) < 32 ? " " : c);
            }
            return out + "\"";
         }
         var parts:Array = [];
         if (value is Array)
         {
            for each (var item:* in value) parts.push(encode(item));
            return "[" + parts.join(",") + "]";
         }
         for (var key:String in value) parts.push(encode(key) + ":" + encode(value[key]));
         return "{" + parts.join(",") + "}";
      }

      private function startDraw(now:int):void
      {
         drawStart = now;
         lastBarWidth = -1;
         if (bowType == 2)
         {
            earlyMs = firstPerson ? settings.compoundEarlyFirstMs : settings.compoundEarlyThirdMs;
            fullMs = settings.compoundFullMs;
         }
         else
         {
            earlyMs = firstPerson ? settings.bowEarlyFirstMs : settings.bowEarlyThirdMs;
            fullMs = settings.bowFullMs;
         }
         if (earlyMs >= fullMs)
         {
            earlyMs = 0;
         }
         if (shot != null && shot.holdMs == null)
         {
            shot.earlyMs = earlyMs;
            shot.fullMs = fullMs;
         }
         bar.visible = true;
      }

      private function resetDraw():void
      {
         drawStart = -1;
         pressAt = -1;
         bar.visible = false;
      }

      private function renderBar(elapsed:int):void
      {
         var fillWidth:int = int(Math.min(1, elapsed / fullMs) * BAR_WIDTH);
         var earlyReached:Boolean = earlyMs > 0 && elapsed >= earlyMs;
         if (fillWidth == lastBarWidth && earlyReached == lastEarlyReached)
         {
            return;
         }
         lastBarWidth = fillWidth;
         lastEarlyReached = earlyReached;

         var left:int = -BAR_WIDTH / 2;
         var fillColor:uint = fillWidth == BAR_WIDTH ? 0xA4E97E : (earlyReached ? 0xF4C570 : 0xEEE5C8);
         bar.graphics.clear();
         bar.graphics.beginFill(0x101710, 0.86);
         bar.graphics.drawRect(left - 2, -2, BAR_WIDTH + 4, BAR_HEIGHT + 4);
         bar.graphics.endFill();
         if (fillWidth > 0)
         {
            bar.graphics.beginFill(fillColor);
            bar.graphics.drawRect(left, 0, fillWidth, BAR_HEIGHT);
            bar.graphics.endFill();
         }
         if (earlyMs > 0)
         {
            var markX:int = left + int(BAR_WIDTH * earlyMs / fullMs);
            bar.graphics.beginFill(earlyReached ? 0x101710 : 0xF4C570);
            bar.graphics.drawRect(markX, -3, 2, BAR_HEIGHT + 6);
            bar.graphics.endFill();
         }
      }

      private function readSettings(candidate:Object):void
      {
         var stored:* = candidate.modStorage.load(SETTINGS_STORE);
         if (stored === false)
         {
            writeSettings(candidate);
            return;
         }

         // xScal validates the JSON. The settings schema is a flat list of integer fields.
         var source:String = String(stored);
         readInteger(source, "attackKey", 1, 255);
         readInteger(source, "attackPad", 0, 2);
         readInteger(source, "profileKey", 1, 255);
         readInteger(source, "firstPerson", 0, 1);
         readInteger(source, "bowFullMs", 100, 10000);
         readInteger(source, "compoundFullMs", 100, 10000);
         readInteger(source, "bowEarlyThirdMs", 0, 10000);
         readInteger(source, "bowEarlyFirstMs", 0, 10000);
         readInteger(source, "compoundEarlyThirdMs", 0, 10000);
         readInteger(source, "compoundEarlyFirstMs", 0, 10000);
         readInteger(source, "logShots", 0, 1);
      }

      private function writeSettings(candidate:Object):void
      {
         var fields:Array = [];
         for (var field:String in settings)
         {
            fields.push('  "' + field + '": ' + settings[field]);
         }
         fields.sort();
         candidate.modStorage.save(SETTINGS_STORE, "{\n" + fields.join(",\n") + "\n}\n");
      }

      // Keeps the F9 choice for the next world. Only firstPerson changes, so a player's own edits
      // and layout stay as they are.
      private function saveProfile():void
      {
         settings.firstPerson = firstPerson ? 1 : 0;
         var stored:* = codeObject.modStorage.load(SETTINGS_STORE);
         if (stored === false)
         {
            writeSettings(codeObject);
            return;
         }
         var source:String = stored as String;
         var open:int = source == null ? -1 : source.indexOf("{");
         if (open < 0)
         {
            return;
         }
         var match:Object = new RegExp('"firstPerson"\\s*:\\s*([^,}\\s]+)').exec(source);
         if (match != null)
         {
            var end:int = match.index + String(match[0]).length;
            source = source.substring(0, end - String(match[1]).length) + settings.firstPerson + source.substring(end);
         }
         else
         {
            var empty:Boolean = source.substring(open + 1).search(/\S/) == source.substring(open + 1).indexOf("}");
            source = source.substring(0, open + 1) + '\n  "firstPerson": ' + settings.firstPerson + (empty ? "\n" : ",") + source.substring(open + 1);
         }
         codeObject.modStorage.save(SETTINGS_STORE, source);
      }

      private function readInteger(source:String, field:String, min:int, max:int):void
      {
         var match:Object = new RegExp('"' + field + '"\\s*:\\s*(\\d+)\\s*(?=[,}])').exec(source);
         if (match != null)
         {
            var value:Number = Number(match[1]);
            if (value >= min && value <= max)
            {
               settings[field] = value;
            }
         }
      }
   }
}
