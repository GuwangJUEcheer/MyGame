package com.mxw.game.world.handlers
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.gameCommon.utils.TimeAD;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtilCore;
   import com.mxw.common.tools.PicTool;
   import com.mxw.data.pvp.OpenPvpMode;
   import com.mxw.game.client.Client;
   import com.mxw.game.client.DataCenter;
   import com.mxw.game.ui.UI;
   import com.mxw.game.world.World;
   import com.mxw.map.Map;
   import com.mxw.roles.Character;
   import com.mxw.uifl.controls.familly.FamillyManager;
   import com.mxw.uifl.controls.husong.HuSongQuestManager;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.controls.muyedazhan.MuYeDaZhanManager;
   import flash.display.DisplayObject;
   import flash.display.Graphics;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.utils.Dictionary;
   import flash.utils.setTimeout;
   
   public class PVPHandler
   {
      
      public static const NAME_COLOR_PLAYER:int = 16776960;
      
      public static const NAME_COLOR_OTHERS:int = 16777215;
      
      public static const NAME_COLOR_EVL1:int = 16627639;
      
      public static const NAME_COLOR_EVL2:int = 16672872;
      
      public static const NAME_COLOR_EVL3:int = 16711680;
      
      public static const NAME_COLOR_EVL4:int = 16515327;
      
      public static const NONE:int = OpenPvpMode.PEACE;
      
      public static const PVP_TEAM:int = OpenPvpMode.PARTY;
      
      public static const PVP_FAMILY:int = OpenPvpMode.FAMILY;
      
      public static const PVP_NONE:int = OpenPvpMode.ALL;
      
      public static const PVP_ZHENYING:int = OpenPvpMode.ZHENYING;
      
      private var pkLevelScope:int;
      
      private var minPkLevel:int;
      
      private var peaceMaps:Array;
      
      public var protectBuffTime:int;
      
      private var _pvpMode:int = 1;
      
      private var _obj:Object = new Object();
      
      private var _lastPvpMode:int;
      
      private var _crimeBuffs:Array = new Array();
      
      private var minPanelLevel:int;
      
      private var _enemies:Dictionary;
      
      private var unprotectedMaps:Array;
      
      private var beatBackDuration:int;
      
      private var _psvEnemies:Dictionary;
      
      public const protect2BuffId:int = 9000301;
      
      private var _obj2:Object = new Object();
      
      public const protectBuffId:int = 9000300;
      
      public function PVPHandler()
      {
         var _loc3_:int = 0;
         super();
         var _loc1_:Object = ImgUtil.getImg("Pvp","open");
         this.minPanelLevel = _loc1_["configLevel"];
         this.beatBackDuration = _loc1_["defenceTime"] * 1000;
         var _loc2_:Object = _loc1_["peaceMaps"];
         this.peaceMaps = [];
         for each(_loc3_ in _loc2_)
         {
            this.peaceMaps.push(_loc3_);
         }
         this.unprotectedMaps = [];
         for each(_loc3_ in _loc1_["unprotectedMaps"])
         {
            this.unprotectedMaps.push(_loc3_);
         }
         this.minPkLevel = _loc1_["pkLevel"];
         this.pkLevelScope = _loc1_["player2playerLevel"];
         this.protectBuffTime = _loc1_["protectTime"];
         this._enemies = new Dictionary();
         this._psvEnemies = new Dictionary();
      }
      
      public static function getInstance() : PVPHandler
      {
         return InstanceManager.createSingletonInstance(PVPHandler);
      }
      
      public function resumePvpMode() : void
      {
         if(Boolean(this._lastPvpMode) && this._lastPvpMode != this.pvpMode)
         {
            switch(this._lastPvpMode)
            {
               case NONE:
               case PVP_NONE:
                  Client.getInstance().requestOpenPvp_changeMode(this._lastPvpMode);
                  break;
               case PVP_TEAM:
                  if(DataCenter.getInstance().isInTroop(World.getInstance().player.objectId))
                  {
                     Client.getInstance().requestOpenPvp_changeMode(this._lastPvpMode);
                  }
                  else
                  {
                     this._lastPvpMode = this.pvpMode;
                  }
                  break;
               case PVP_FAMILY:
                  if(FamillyManager.getInstance().getMemberById(World.getInstance().player.objectId))
                  {
                     Client.getInstance().requestOpenPvp_changeMode(this._lastPvpMode);
                  }
                  else
                  {
                     this._lastPvpMode = this.pvpMode;
                  }
            }
         }
      }
      
      private function hasCrimeBuff(param1:int) : Boolean
      {
         return this._crimeBuffs.indexOf(param1) != -1;
      }
      
      public function setCharNameByCrime(param1:int, param2:int, param3:Boolean) : void
      {
         var _loc9_:int = 0;
         if(MuYeDaZhanManager.getInstance().isInMuYeDaZhan)
         {
            return;
         }
         var _loc4_:Object = ImgUtil.getImg(ImgType.Buff,"PK");
         var _loc5_:Object = ObjectAccessor.getFromObject(_loc4_,"crimeS");
         var _loc6_:Object = ObjectAccessor.getFromObject(_loc4_,"crimeC");
         var _loc7_:Object = ObjectAccessor.getFromObject(_loc4_,"crimeB");
         var _loc8_:Object = ObjectAccessor.getFromObject(_loc4_,"crimeA");
         if(param2 >= _loc5_.begin)
         {
            _loc9_ = NAME_COLOR_EVL4;
         }
         else if(param2 >= _loc8_.begin)
         {
            _loc9_ = NAME_COLOR_EVL3;
         }
         else if(param2 >= _loc7_.begin)
         {
            _loc9_ = NAME_COLOR_EVL2;
         }
         else if(param2 >= _loc6_.begin)
         {
            _loc9_ = NAME_COLOR_EVL1;
         }
         else
         {
            _loc9_ = param3 ? NAME_COLOR_PLAYER : NAME_COLOR_OTHERS;
         }
         if(API.map.nowInMuVsXiao)
         {
            _loc9_ = param3 ? NAME_COLOR_PLAYER : NAME_COLOR_OTHERS;
         }
         var _loc10_:Character = CharacterHandler.getInstance().getCharacter(param1);
         if(Boolean(_loc10_) && KuaFuManager.getInstance().channelType != KuaFuManager.CHANNELTYPE_JINGJI)
         {
            _loc10_.setNameColor(_loc9_);
         }
      }
      
      public function remvoePsvEnemy(param1:int) : void
      {
         delete this._psvEnemies[param1];
      }
      
      public function removeGuajiProtection(param1:int) : void
      {
         var _loc2_:Character = null;
         if(param1 == World.getInstance().player.objectId)
         {
            UI.getInstance().content.buffPanel.removeBuff(this.protect2BuffId);
            World.getInstance().player.isGuajiProtected = false;
            UI.getInstance().addNotice(this.getGuajiProtectloseBuff());
         }
         else
         {
            _loc2_ = CharacterHandler.getInstance().getCharacter(param1);
            if(_loc2_)
            {
               _loc2_.isGuajiProtected = false;
            }
         }
      }
      
      public function notePvpMode() : void
      {
         this._lastPvpMode = this.pvpMode;
      }
      
      public function tick(param1:int) : void
      {
         var _loc2_:* = undefined;
         for(_loc2_ in this._enemies)
         {
            this._enemies[_loc2_] -= param1;
            if(this._enemies[_loc2_] < 0)
            {
               this._enemies[_loc2_] = null;
               delete this._enemies[_loc2_];
            }
         }
         for(_loc2_ in this._psvEnemies)
         {
            this._psvEnemies[_loc2_] -= param1;
            if(this._psvEnemies[_loc2_] < 0)
            {
               this._psvEnemies[_loc2_] = null;
               delete this._psvEnemies[_loc2_];
            }
         }
      }
      
      public function addWarFieldBuff(param1:int) : void
      {
         var _loc2_:int = SkillHandler.getInstance().PVP_BUFF_BASE_ID + 1;
         if(param1 == 0)
         {
            UI.getInstance().content.buffPanel.removeBuff(_loc2_);
            return;
         }
         var _loc3_:Object = ImgUtil.getImg(ImgType.Buff,"PK");
         var _loc4_:Object = _loc3_["warfield_enter"];
         var _loc5_:String = ObjectAccessor.getFromObject(_loc4_,"buffName") || "";
         var _loc6_:String = ObjectAccessor.getFromObject(_loc4_,"buffDesc") || "";
         _loc6_ += "\n" + LangUtilCore.get("END_TIME_IS") + TimeAD.timestampToString(param1 * 1000,true);
         var _loc7_:DisplayObject = this.getIcon(ObjectAccessor.getFromObject(_loc4_,["icon","value"]));
         var _loc8_:Object = {
            "skillId":_loc2_,
            "name":_loc5_,
            "remainTime":21000000001,
            "totalTime":21000000001,
            "desc":_loc6_,
            "icon":_loc7_
         };
         UI.getInstance().content.buffPanel.autoRemove = true;
         UI.getInstance().content.buffPanel.addBuff(_loc8_);
      }
      
      private function addGuajiProtection1() : void
      {
         this.addPlayerProtection(this._obj2[0],this._obj2[1],this._obj2[2],this._obj[3]);
      }
      
      public function removeFlagNoProtection(param1:int) : void
      {
         var _loc2_:Character = null;
         if(param1 == World.getInstance().player.objectId)
         {
            UI.getInstance().content.buffPanel.removeBuff(SkillHandler.getInstance().FLAG_FIGHT_BUFF_ID);
            World.getInstance().player.isFlagFighting = false;
         }
         else
         {
            _loc2_ = CharacterHandler.getInstance().getCharacter(param1);
            if(_loc2_)
            {
               _loc2_.isFlagFighting = false;
            }
         }
      }
      
      public function isUnprotectedMap(param1:int) : Boolean
      {
         return this.unprotectedMaps.indexOf(param1) != -1;
      }
      
      private function addPlayerProtection1() : void
      {
         this.addPlayerProtection(this._obj[0],this._obj[1],this._obj[2],this._obj[3]);
      }
      
      public function canAttackPlayer(param1:Character) : Boolean
      {
         if(!Config.ENABLE_PVP)
         {
            return false;
         }
         if(param1.showHuSongIcon && !HuSongQuestManager.getInstance().isDoubleTime)
         {
            return false;
         }
         if(Boolean(API.map.nowIn3v3) || Boolean(API.map.nowInNinja3v3) || Boolean(API.map.nowInZhanChang) || Boolean(API.map.nowInKuaFu))
         {
            if(API.map.nowIn3v3 || API.map.nowInNinja3v3)
            {
               if(DataCenter.getInstance().isInTroop(param1.objectId))
               {
                  return false;
               }
            }
            return true;
         }
         if(this.isEnemy(param1.objectId))
         {
            return true;
         }
         switch(this.pvpMode)
         {
            case NONE:
               return false;
            case PVP_TEAM:
               if(DataCenter.getInstance().isInTroop(param1.objectId))
               {
                  return false;
               }
               break;
            case PVP_FAMILY:
               if(FamillyManager.getInstance().getMemberById(param1.objectId))
               {
                  return false;
               }
               break;
            case PVP_ZHENYING:
               if(MuYeDaZhanManager.getInstance().isSameZhenYing(param1.objectId))
               {
                  return false;
               }
         }
         if(!param1.isProtectedInPeaceMap())
         {
            return true;
         }
         if(this.isPeaceMap(Map.getInstance().data.id))
         {
            return false;
         }
         if(DataCenter.getInstance().stats.level < this.minPkLevel)
         {
            return false;
         }
         if(param1.charinfo.level < this.minPkLevel)
         {
            return false;
         }
         if(param1.isPvpProtected || param1.isGuajiProtected)
         {
            return false;
         }
         return true;
      }
      
      public function clearEnemy() : void
      {
         var _loc1_:* = undefined;
         for(_loc1_ in this._enemies)
         {
            delete this._enemies[_loc1_];
         }
      }
      
      public function getNoAttackWarning(param1:Character) : String
      {
         if(Boolean(API.map.nowIn3v3) || Boolean(API.map.nowInNinja3v3) || Boolean(API.map.nowInZhanChang) || Boolean(API.map.nowInKuaFu))
         {
            return "";
         }
         if(param1.isDead())
         {
            return "";
         }
         if(API.player.isDie)
         {
            return LangUtilCore.get("WARNING_DEAD_NO_ATTACK");
         }
         if(param1.showHuSongIcon && !HuSongQuestManager.getInstance().isDoubleTime)
         {
            return LangUtilCore.get("PVP_HUSONG_NO_ATTACK");
         }
         switch(this.pvpMode)
         {
            case NONE:
               return LangUtilCore.get("PVP_PEACE_NO_ATTACK");
            case PVP_TEAM:
               if(DataCenter.getInstance().isInTroop(param1.objectId))
               {
                  return LangUtilCore.get("PVP_SAME_TEAM_NO_ATTACK");
               }
               break;
            case PVP_FAMILY:
               if(FamillyManager.getInstance().getMemberById(param1.objectId))
               {
                  return LangUtilCore.get("PVP_SAME_FAMILY_NO_ATTACK");
               }
               break;
            case PVP_ZHENYING:
               if(MuYeDaZhanManager.getInstance().isSameZhenYing(param1.objectId))
               {
                  return LangUtilCore.get("PVP_SAME_ZHENYING_NO_ATTACK");
               }
         }
         if(this.isPeaceMap(Map.getInstance().data.id) && param1.isProtectedInPeaceMap())
         {
            return LangUtilCore.get("PVP_PEACE_MAP_NO_ATTACK");
         }
         if(DataCenter.getInstance().stats.level < this.minPkLevel)
         {
            return LangUtilCore.get("PVP_LOW_LEVEL_NO_ATTACK").replace("1%",this.minPkLevel);
         }
         if(param1.charinfo.level < this.minPkLevel)
         {
            return LangUtilCore.get("PVP_TARGET_LOW_LEVEL_NO_ATTACK").replace("1%",this.minPkLevel);
         }
         if(param1.isPvpProtected)
         {
            return LangUtilCore.get("PVP_REALIVE_PROTECTION_NO_ATTACK");
         }
         if(param1.isGuajiProtected)
         {
            return LangUtilCore.get("PVP_NIGHT_PROTECTION_NO_ATTACK");
         }
         return "";
      }
      
      public function removePlayerProtection(param1:int) : void
      {
         var _loc2_:Character = null;
         if(param1 == World.getInstance().player.objectId)
         {
            UI.getInstance().content.buffPanel.removeBuff(this.protectBuffId);
            World.getInstance().player.isPvpProtected = false;
         }
         else
         {
            _loc2_ = CharacterHandler.getInstance().getCharacter(param1);
            if(_loc2_)
            {
               _loc2_.isPvpProtected = false;
            }
         }
      }
      
      public function getGuajiProtectloseBuff() : String
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Buff,"PK");
         var _loc2_:Object = _loc1_["hangProtect"];
         return ObjectAccessor.getFromObject(_loc2_,"loseBuff") || "";
      }
      
      public function getGuajiProtectGainBuff() : String
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Buff,"PK");
         var _loc2_:Object = _loc1_["hangProtect"];
         return ObjectAccessor.getFromObject(_loc2_,"gainBuff") || "";
      }
      
      public function canAttackSpousePlayer(param1:Character, param2:Character) : Boolean
      {
         if(this.isPeaceMap(Map.getInstance().data.id))
         {
            if(!param2.isProtectedInPeaceMap() && !param1.isProtectedInPeaceMap())
            {
               return true;
            }
            return false;
         }
         return true;
      }
      
      public function addFlagNoProtection(param1:int, param2:int) : void
      {
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:* = undefined;
         var _loc8_:DisplayObject = null;
         var _loc9_:Object = null;
         var _loc10_:Character = null;
         if(param1 == World.getInstance().player.objectId)
         {
            _loc3_ = ImgUtil.getImg(ImgType.Buff,"PK");
            _loc4_ = _loc3_["flagwar"];
            _loc5_ = ObjectAccessor.getFromObject(_loc4_,"buffName") || "";
            _loc6_ = ObjectAccessor.getFromObject(_loc4_,"buffDesc") || "";
            _loc6_ += "\n<font color=\'#ff0000\'>" + LangUtilCore.get("END_TIME_IS") + TimeAD.timestampToString(param2 * 1000,true) + "</font>";
            _loc7_ = ObjectAccessor.getFromObject(_loc4_,["icon","value"]);
            _loc8_ = this.getIcon(_loc7_) || new Sprite();
            _loc9_ = {
               "skillId":SkillHandler.getInstance().FLAG_FIGHT_BUFF_ID,
               "name":_loc5_,
               "remainTime":21000000001,
               "totalTime":21000000001,
               "desc":_loc6_,
               "icon":_loc8_
            };
            _loc9_.updateToolTip = true;
            UI.getInstance().content.buffPanel.addBuff(_loc9_);
            World.getInstance().player.isFlagFighting = true;
         }
         else
         {
            _loc10_ = CharacterHandler.getInstance().getCharacter(param1);
            if(_loc10_)
            {
               _loc10_.isFlagFighting = true;
            }
         }
      }
      
      public function signEnemy(param1:int, param2:int = 0) : void
      {
         if(World.getInstance().player.isDie)
         {
            return;
         }
         if(param2 > 0)
         {
            this._enemies[param1] = param2 * 1000;
         }
         else
         {
            this._enemies[param1] = this.beatBackDuration;
         }
      }
      
      public function canOpenPKPanel() : Boolean
      {
         return DataCenter.getInstance().stats.level >= this.minPanelLevel;
      }
      
      public function addGuajiProtection(param1:int, param2:int) : void
      {
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:DisplayObject = null;
         var _loc8_:Object = null;
         var _loc9_:String = null;
         var _loc10_:Character = null;
         if(!World.getInstance().player)
         {
            this._obj[0] = param1;
            this._obj[1] = param2;
            setTimeout(this.addGuajiProtection1,3000);
            return;
         }
         if(param1 == World.getInstance().player.objectId)
         {
            _loc3_ = ImgUtil.getImg(ImgType.Buff,"PK");
            _loc4_ = _loc3_["hangProtect"];
            _loc5_ = ObjectAccessor.getFromObject(_loc4_,"buffName") || "";
            _loc6_ = ObjectAccessor.getFromObject(_loc4_,"buffDesc") || "";
            _loc7_ = PicTool.getSkillPic(this.protect2BuffId) || new Sprite();
            _loc8_ = {
               "skillId":this.protect2BuffId,
               "name":_loc5_,
               "remainTime":param2,
               "totalTime":21000000001,
               "desc":_loc6_,
               "icon":_loc7_
            };
            UI.getInstance().content.buffPanel.addBuff(_loc8_);
            World.getInstance().player.isGuajiProtected = true;
            _loc9_ = ObjectAccessor.getFromObject(_loc4_,"gainBuff") || "";
            UI.getInstance().addNotice(_loc9_);
         }
         else
         {
            _loc10_ = CharacterHandler.getInstance().getCharacter(param1);
            if(_loc10_)
            {
               _loc10_.isGuajiProtected = true;
            }
         }
      }
      
      public function isPsvEnemy(param1:int) : Boolean
      {
         return this._psvEnemies[param1] != null;
      }
      
      public function signPsvEnemy(param1:int, param2:int = 0) : void
      {
         if(param2 > 0)
         {
            this._enemies[param1] = param2 * 1000;
         }
         else
         {
            this._psvEnemies[param1] = this.beatBackDuration;
         }
      }
      
      public function set pvpMode(param1:int) : void
      {
         this._pvpMode = param1;
         if(this._pvpMode != PVPHandler.PVP_ZHENYING)
         {
            API.ui.content.charactorInfoPane.pvpMode = this._pvpMode;
         }
      }
      
      public function addPlayerProtection(param1:int, param2:String, param3:int, param4:int) : void
      {
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:String = null;
         var _loc8_:String = null;
         var _loc9_:DisplayObject = null;
         var _loc10_:Object = null;
         var _loc11_:Character = null;
         if(!World.getInstance().player)
         {
            this._obj[0] = param1;
            this._obj[1] = param2;
            this._obj[2] = param3;
            this._obj[3] = param4;
            setTimeout(this.addPlayerProtection1,3000);
            return;
         }
         if(param1 == World.getInstance().player.objectId)
         {
            _loc5_ = ImgUtil.getImg(ImgType.Buff,"PK");
            _loc6_ = _loc5_["protect"];
            _loc7_ = ObjectAccessor.getFromObject(_loc6_,"buffName") || "";
            _loc8_ = ObjectAccessor.getFromObject(_loc6_,"buffDesc") || "";
            _loc8_ = LangUtilCore.get("YOU_ARE_KILLED_BY_SOMEONE").replace("%1","<font color=\'#ff0000\'>" + param2 + "</font>") + _loc8_;
            _loc9_ = PicTool.getSkillPic(this.protectBuffId) || new Sprite();
            _loc10_ = {
               "skillId":this.protectBuffId,
               "name":_loc7_,
               "remainTime":param3,
               "totalTime":param4,
               "desc":_loc8_,
               "icon":_loc9_
            };
            UI.getInstance().content.buffPanel.addBuff(_loc10_);
            World.getInstance().player.isPvpProtected = true;
         }
         else
         {
            _loc11_ = CharacterHandler.getInstance().getCharacter(param1);
            if(_loc11_)
            {
               _loc11_.isPvpProtected = true;
            }
         }
      }
      
      public function isPeaceMap(param1:int) : Boolean
      {
         return this.peaceMaps.indexOf(param1) != -1;
      }
      
      public function canBePlayerAttack(param1:Character) : Boolean
      {
         if(!Config.ENABLE_PVP)
         {
            return false;
         }
         if(Boolean(API.map.nowIn3v3) || Boolean(API.map.nowInNinja3v3) || Boolean(API.map.nowInZhanChang) || KuaFuManager.getInstance().isInKuaFuBattle)
         {
            return true;
         }
         if(!World.getInstance().player.isProtectedInPeaceMap())
         {
            return true;
         }
         if(this.isPeaceMap(Map.getInstance().data.id))
         {
            return false;
         }
         if(DataCenter.getInstance().stats.level < this.minPkLevel)
         {
            return false;
         }
         if(World.getInstance().player.isPvpProtected || World.getInstance().player.isGuajiProtected)
         {
            return false;
         }
         return true;
      }
      
      public function removeEnemy(param1:int) : void
      {
         delete this._enemies[param1];
      }
      
      public function get pvpMode() : int
      {
         return this._pvpMode;
      }
      
      private function getIcon(param1:*) : MovieClip
      {
         var _loc2_:ByteArrayImage = new ByteArrayImage();
         _loc2_.data = param1;
         var _loc3_:MovieClip = new MovieClip();
         var _loc4_:Graphics = _loc3_.graphics;
         _loc4_.clear();
         _loc4_.beginFill(0,0);
         _loc4_.drawRect(0,0,40,40);
         _loc4_.endFill();
         _loc3_.addChild(_loc2_);
         return _loc3_;
      }
      
      public function checkAddCrimeBuff(param1:int) : void
      {
         var _loc7_:Object = null;
         var _loc9_:String = null;
         var _loc10_:String = null;
         var _loc11_:DisplayObject = null;
         var _loc12_:Object = null;
         var _loc2_:Object = ImgUtil.getImg(ImgType.Buff,"PK");
         var _loc3_:Object = ObjectAccessor.getFromObject(_loc2_,"crimeC");
         var _loc4_:Object = ObjectAccessor.getFromObject(_loc2_,"crimeB");
         var _loc5_:Object = ObjectAccessor.getFromObject(_loc2_,"crimeA");
         var _loc6_:Object = ObjectAccessor.getFromObject(_loc2_,"crimeS");
         UI.getInstance().content.buffPanel.removeBuff(_loc6_["iconSkillId"]);
         UI.getInstance().content.buffPanel.removeBuff(_loc5_["iconSkillId"]);
         UI.getInstance().content.buffPanel.removeBuff(_loc4_["iconSkillId"]);
         UI.getInstance().content.buffPanel.removeBuff(_loc3_["iconSkillId"]);
         if(param1 >= _loc6_.begin)
         {
            _loc7_ = _loc6_;
         }
         else if(param1 >= _loc5_.begin)
         {
            _loc7_ = _loc5_;
         }
         else if(param1 >= _loc4_.begin)
         {
            _loc7_ = _loc4_;
         }
         else
         {
            if(param1 < _loc3_.begin)
            {
               return;
            }
            _loc7_ = _loc3_;
         }
         var _loc8_:int = int(_loc7_["iconSkillId"]);
         if(Boolean(_loc7_) && !this.hasCrimeBuff(_loc8_))
         {
            _loc9_ = ObjectAccessor.getFromObject(_loc7_,"buffName") || "";
            _loc10_ = ObjectAccessor.getFromObject(_loc7_,"buffDesc") || "";
            _loc11_ = PicTool.getSkillPic(_loc8_) || new Sprite();
            _loc12_ = {
               "skillId":_loc8_,
               "name":_loc9_,
               "remainTime":21000000001,
               "totalTime":21000000001,
               "desc":_loc10_,
               "icon":_loc11_
            };
            UI.getInstance().content.buffPanel.addBuff(_loc12_);
         }
      }
      
      public function isEnemy(param1:int) : Boolean
      {
         return this._enemies[param1] != null;
      }
   }
}

