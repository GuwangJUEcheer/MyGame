package com.mxw.game.world.handlers
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.config.SysCfg;
   import com.mxw.common.gameCommon.display.ITick;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.CharType;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.LangUtilCore;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.data.AttackColor;
   import com.mxw.data.CharLookUpdateInfo;
   import com.mxw.data.SpawnPlayerInfo;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.data.item.EquippedInfo;
   import com.mxw.game.client.Client;
   import com.mxw.game.client.DataCenter;
   import com.mxw.game.ui.UI;
   import com.mxw.game.world.World;
   import com.mxw.map.Map;
   import com.mxw.roles.Character;
   import com.mxw.roles.DafautlLook;
   import com.mxw.roles.avatar.CharacterSprite;
   import com.mxw.roles.avatar.ICharcterSprite;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.roles.controllers.CommandController;
   import com.mxw.roles.enums.Action;
   import com.mxw.roles.enums.Flags;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.skills.effects.EffectHandler;
   import com.mxw.skills.effects.ExplodeEffect;
   import com.mxw.skills.effects.num.ColorNumber;
   import com.mxw.uifl.controls.familly.FamillyManager;
   import com.mxw.uifl.uiManage.FriendChatManage;
   import flash.geom.Point;
   import flash.utils.Dictionary;
   import p.logging.ILogger;
   import p.logging.Log;
   
   public class CharacterHandler extends AbstractHandler
   {
      
      private static const _logger:ILogger = Log.getLogger("CharacterHandler");
      
      public static const HEAL_TIME_SIN:int = 10000;
      
      private static const SMALL_MAP_SYNC_INTERVAL:int = 100;
      
      protected var _characters:Dictionary = new Dictionary();
      
      protected var _smallMapStatCache:Dictionary = new Dictionary();
      
      protected var _smallMapSyncLeft:int = 0;
      
      private var _tempMovePlayerToNPC:Object;
      
      private var _tempMovePlayerToMapWorldMap:Object;
      
      private var _tempMovePlayerToMob:Object;
      
      private var currMapPathFindObj:Object;
      
      private var _tempMovePalyerToMap:Object;
      
      public function CharacterHandler()
      {
         super();
      }
      
      public static function getInstance() : CharacterHandler
      {
         return InstanceManager.createSingletonInstance(CharacterHandler);
      }
      
      public function setCharHp(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:Character = this.getCharacter(param1);
         if(_loc4_ == null)
         {
            return;
         }
         _loc4_.setHpBarValue(param2,param3);
      }
      
      public function set showOtherCharacterName(param1:Boolean) : void
      {
         var _loc2_:* = undefined;
         for(_loc2_ in this._characters)
         {
            (this._characters[_loc2_] as Character).setNamePaneVisible(param1);
         }
      }
      
      public function removeAll() : void
      {
         var _loc1_:* = undefined;
         for(_loc1_ in this._characters)
         {
            this.removeCharacter(_loc1_);
         }
      }
      
      public function removeCharacter(param1:int) : void
      {
         var _loc3_:* = undefined;
         var _loc2_:Character = this._characters[param1];
         if(_loc2_)
         {
            if(API.targetHandler.curTarget == _loc2_)
            {
               API.targetHandler.curTarget = null;
            }
            if(API.targetHandler.viewTarget == _loc2_)
            {
               API.targetHandler.viewTarget = null;
            }
            if(API.targetHandler.mouseOverTarget == _loc2_)
            {
               API.targetHandler.mouseOverTarget = null;
            }
            ALayerManager.getInstance().removeChild(_loc2_);
            if(_loc2_ == API.world.globalOverTarget)
            {
               _loc2_.handleOutMe();
            }
            _loc2_.removeAllPane();
            SmallMapHandler.getInstance().removeChar(param1);
            _loc2_.controller = null;
            _loc2_.sampler = null;
            if(DataCenter.getInstance().isInTroop(_loc2_.objectId))
            {
               _loc3_ = UI.getInstance().content.troopHPPane;
               if(_loc3_)
               {
                  _loc3_.updateMemStatus(_loc2_.objectId,false);
               }
            }
            _loc2_ = null;
         }
         else
         {
            _logger.debug("character removed failure, no such objectId = {0}",param1);
         }
         delete this._smallMapStatCache[param1];
         delete this._characters[param1];
      }
      
      public function isPlayerInMyFamily(param1:int) : Boolean
      {
         return FamillyManager.getInstance().getMemberById(param1) != null;
      }
      
      public function addCharacter(param1:SpawnPlayerInfo) : void
      {
         var _loc9_:EquippedInfo = null;
         var _loc11_:String = null;
         var _loc12_:* = undefined;
         var _loc13_:Boolean = param1.charType == -9030;
         var _loc14_:Character = null;
         var _loc15_:* = undefined;
         if(this._characters[param1.charId])
         {
            return;
         }
         var _loc2_:Character = new Character();
         _loc2_.objectId = param1.charId;
         _loc2_.charinfo = param1;
         _loc2_.nameMain = param1.name;
         _loc2_.namePrifix = _loc13_ ? "" : CharType.getCharTypeForCharName(param1.charType);
         _loc2_.showName();
         _loc2_.x = param1.position.x;
         _loc2_.y = param1.position.y - 1;
         _loc2_.controller = new CommandController();
         _loc2_.status = param1.stance;
         _loc2_.healPartnerId = param1.healPartnerId;
         var _loc3_:Object = Flags.int2flags(param1.flag);
         _loc2_.climbing = _loc3_.climbing;
         _loc2_.grounded = _loc3_.grounded;
         _loc2_.currFootholdId = param1.fh;
         _loc2_.setMaiExploedCount(param1.look.maiListId,param1.look.maiExplodedCount);
         _loc2_.updatePaiHangTitle(param1.paihangList);
         _loc2_.updateChengHao(param1.chengjiuTitle);
         _loc2_.setTotalSkillLevel(param1.skillLevel);
         _loc2_.setLianzhanEffect(param1.lianzhanStage);
         var _loc4_:Object = DafautlLook.getDefaultLook();
         var _loc5_:int = param1.look.skinColor;
         var _loc6_:int = param1.look.face;
         var _loc7_:int = param1.look.lingEquip;
         var _loc8Color_:int = param1.look.lingQiColor;
         _loc4_.skin = _loc5_;
         _loc4_.face = _loc6_;
         _loc4_.lingQiFace = _loc7_;
         _loc4_.lingQiColor = _loc8Color_;
         var _loc8_:Array = param1.look.myEquipments;
         var _loc10_:int = 0;
         while(_loc10_ < _loc8_.length)
         {
            _loc9_ = _loc8_[_loc10_];
            _loc11_ = EquipmentPosition.getAttriNameFromPos(_loc9_.position);
            if(null != _loc11_)
            {
               _loc4_[_loc11_] = _loc9_.itemId;
            }
            _loc10_++;
         }
         _loc2_.initialize(_loc4_);
         if(_loc13_)
         {
            _loc2_.characterAnimation.render();
         }
         _loc2_.updateCharState();
         this._characters[_loc2_.objectId] = _loc2_;
         if(DataCenter.getInstance().isInTroop(_loc2_.objectId))
         {
            _loc12_ = UI.getInstance().content.troopHPPane;
            if(_loc12_)
            {
               _loc12_.updateMemStatus(_loc2_.objectId,true);
            }
            _loc2_.showHpBar(true);
         }
         _loc2_.setAnimationVisible(!SysCfg.getInstance().hideCharAnimation);
         _loc2_.setNamePaneVisible(!SysCfg.getInstance().hideCharName);
         _loc2_.showLingQi(!SysCfg.getInstance().isCloseLingQiTeXiao);
         if(_loc2_.currFoothold)
         {
            ALayerManager.getInstance().getALayer(_loc2_.currFoothold.index1).addChild(_loc2_);
         }
         else
         {
            ALayerManager.getInstance().getALayer(7).addChild(_loc2_);
         }
         if(_loc13_)
         {
            if(param1.name == DataCenter.getInstance().stats.name)
            {
               _loc14_ = API.player;
            }
            else
            {
               for(_loc15_ in this._characters)
               {
                  if(this._characters[_loc15_].charinfo && this._characters[_loc15_].charinfo.charType != -9030 && this._characters[_loc15_].charinfo.name == param1.name)
                  {
                     _loc14_ = this._characters[_loc15_];
                     break;
                  }
               }
            }
            _loc2_.copyVisibleAppearanceFrom(_loc14_);
            _loc2_.setAnimationVisible(!SysCfg.getInstance().hideCharAnimation);
            _loc2_.setNamePaneVisible(!SysCfg.getInstance().hideCharName);
            _loc2_.showLingQi(!SysCfg.getInstance().isCloseLingQiTeXiao);
            _loc2_.tick(1);
         }
         API.pvpHandler.setCharNameByCrime(param1.charId,param1.crime,false);
      }
      
      public function checkInSameMap(param1:int) : Boolean
      {
         if(this._characters[param1])
         {
            return true;
         }
         return false;
      }
      
      public function showLingQi(param1:Boolean) : void
      {
         var _loc2_:Character = null;
         World.getInstance().player.showLingQi(param1);
         for each(_loc2_ in this._characters)
         {
            _loc2_.showLingQi(param1);
         }
      }
      
      public function updateCharLook(param1:CharLookUpdateInfo) : void
      {
         var _loc3_:ICharcterSprite = null;
         var _loc4_:String = null;
         var _loc5_:EquippedInfo = null;
         var _loc6_:PortraitHead = null;
         var _loc7_:Character = null;
         var _loc8_:Object = null;
         var _loc9_:* = undefined;
         var _loc2_:Character = this.getCharacter(param1.charId);
         if(_loc2_)
         {
            if(param1.charId == DataCenter.getInstance().playerId)
            {
               API.dataCenter.stats.skinColor = param1.charLook.skinColor;
               API.dataCenter.stats.face = param1.charLook.face;
               API.dataCenter.stats.lingFace = param1.charLook.lingEquip;
               API.dataCenter.stats.lingQiColor = param1.charLook.lingQiColor;
               if(API.ui.content.charWindow)
               {
                  API.ui.content.charWindow.setMyImgChar(0);
               }
               _loc6_ = new PortraitHead();
               _loc6_.skin = param1.charLook.face;
               UI.getInstance().content.charactorInfoPane.setCharacterImage(_loc6_);
            }
            else
            {
               if(API.map.nowInMuVsXiao)
               {
                  return;
               }
               _loc2_.charinfo.itemEffect = param1.itemEffect;
               _loc2_.charinfo.look.skinColor = param1.charLook.skinColor;
               _loc2_.charinfo.look.face = param1.charLook.face;
               _loc2_.charinfo.look.lingEquip = param1.charLook.lingEquip;
               _loc2_.charinfo.look.lingQiColor = param1.charLook.lingQiColor;
               _loc2_.charinfo.look.myEquipments = param1.charLook.myEquipments;
               _loc7_ = TargetHandler.getInstance().viewTarget as Character;
               if(_loc7_ != null && _loc7_ == _loc2_)
               {
                  _loc8_ = {};
                  _loc8_.type = 1;
                  _loc8_.id = _loc2_.charinfo.charId;
                  _loc8_.objectId = _loc2_.objectId;
                  _loc8_.name = _loc2_.charinfo.name;
                  _loc8_.level = _loc2_.charinfo.level;
                  _loc8_.jobId = _loc2_.charinfo.job;
                  _loc8_.gender = _loc2_.charinfo.look.gender;
                  _loc8_.face = _loc2_.charinfo.look.face;
                  _loc8_.hp = -1;
                  _loc9_ = API.ui.content;
                  _loc9_.setDOShow2(_loc9_.detailsWindow,true);
                  _loc9_.detailsWindow.setData(_loc8_);
               }
            }
            _loc3_ = _loc2_.characterAnimation;
            _loc3_.clearEquip();
            _loc3_.skin = param1.charLook.skinColor;
            _loc3_.face = param1.charLook.face;
            _loc3_.lingQiFace = param1.charLook.lingEquip;
            _loc3_.lingQiColor = param1.charLook.lingQiColor;
            _loc2_.setMaiExploedCount(param1.charLook.maiListId,param1.charLook.maiExplodedCount);
            for each(_loc5_ in param1.charLook.myEquipments)
            {
               _loc4_ = EquipmentPosition.getAttriNameFromPos(_loc5_.position);
               if((_loc3_ as Object).hasOwnProperty(_loc4_))
               {
                  _loc3_[_loc4_] = _loc5_.itemId;
               }
            }
            if(_loc3_ is CharacterSprite)
            {
               _loc3_.refreshLingQiAppearance();
            }
         }
      }
      
      private function __confirmMovePlayerToMob(param1:int) : void
      {
         API.gameKey.setKeyControl(-1,0);
         if(param1 == 1)
         {
            API.player.stopDoubleHeal();
            this.MovePlayerToMob(this._tempMovePlayerToMob.mapid,this._tempMovePlayerToMob.mobid);
         }
         this._tempMovePlayerToMob = null;
      }
      
      public function hideChengjiuTitle(param1:int) : void
      {
         var _loc2_:Character = this.getCharacter(param1);
         if(_loc2_)
         {
            _loc2_.hideChenghao();
         }
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:Character = null;
         var _loc3_:* = undefined;
         var _loc4_:int = 0;
         var _loc5_:Boolean = false;
         this.tickHealDouble(API.player,param1);
         this._smallMapSyncLeft -= param1;
         if(this._smallMapSyncLeft <= 0)
         {
            this._smallMapSyncLeft = SMALL_MAP_SYNC_INTERVAL;
            _loc5_ = true;
         }
         for(_loc3_ in this._characters)
         {
            _loc2_ = this._characters[_loc3_];
            _loc2_.tick(param1);
            if(!_loc2_.inLayerNow)
            {
               if(_loc2_.currFoothold)
               {
                  ALayerManager.getInstance().getALayer(_loc2_.currFoothold.index1).addChild(_loc2_);
               }
               else
               {
                  ALayerManager.getInstance().getALayer(7).addChild(_loc2_);
               }
            }
            this.tickHealDouble(_loc2_,param1);
            _loc4_ = _loc2_.showStatInSmallMap;
            if(_loc5_ || this._smallMapStatCache[_loc3_] !== _loc4_)
            {
               this._smallMapStatCache[_loc3_] = _loc4_;
               SmallMapHandler.getInstance().addChar(_loc3_,_loc4_,_loc2_.characterName);
            }
         }
      }
      
      public function getCharacterName(param1:int) : String
      {
         var _loc2_:Character = null;
         if(World.getInstance().player.objectId == param1)
         {
            return DataCenter.getInstance().stats.name;
         }
         _loc2_ = this._characters[param1];
         if(Boolean(_loc2_) && Boolean(_loc2_.charinfo))
         {
            return _loc2_.charinfo.name;
         }
         return null;
      }
      
      public function stopPathFind() : void
      {
         if(API.world && API.player)
         {
            API.player.stopPathFind();
         }
      }
      
      public function updateCharState(param1:int) : void
      {
         var _loc2_:Character = this.getCharacter(param1);
         if(_loc2_)
         {
            _loc2_.updateCharState();
         }
      }
      
      public function onUpdateCharAttackColor(param1:int, param2:int) : void
      {
         var _loc3_:Character = this.getCharacter(param1);
         if(_loc3_)
         {
            _loc3_.removeSkillEffect(Job0.XueJiBanBuff1);
            _loc3_.removeSkillEffect(Job0.XueJiBanBuff2);
            if(param2 != AttackColor.NONE)
            {
               _loc3_.addSkillEffect(param2 == AttackColor.YELLOW ? Job0.XueJiBanBuff1 : Job0.XueJiBanBuff2);
            }
            if(_loc3_ == API.player)
            {
               SkillHandler.getInstance().addXueJiBanBuff(param2);
            }
         }
      }
      
      private function __confirmMovePalyerToMap(param1:int) : void
      {
         API.gameKey.setKeyControl(-1,0);
         if(param1 == 1)
         {
            API.player.stopDoubleHeal();
            this.MovePlayerToMap(this._tempMovePalyerToMap.mapid,this._tempMovePalyerToMap.portalid,this._tempMovePalyerToMap.lifeid);
         }
         this._tempMovePalyerToMap = null;
      }
      
      public function setCharState(param1:int, param2:int) : void
      {
         var _loc3_:Character = this.getCharacter(param1);
         if(_loc3_)
         {
            _loc3_.setCharState(param2);
         }
      }
      
      public function getCharAliveLookJustFace(param1:int) : ITick
      {
         var _loc2_:CharacterSprite = new CharacterSprite();
         _loc2_.clearEquip();
         _loc2_.face = param1;
         _loc2_.setAction(Action.stand);
         _loc2_.render();
         _loc2_.play();
         return _loc2_;
      }
      
      public function getPostionStrFromPos(param1:Number, param2:Number) : String
      {
         var _loc3_:int = 150;
         var _loc4_:Character = API.player;
         var _loc5_:Number = _loc4_.x;
         var _loc6_:Number = _loc4_.y;
         if(param2 < _loc6_ - _loc3_)
         {
            if(param1 < _loc5_ - _loc3_)
            {
               return "↖";
            }
            if(param1 >= _loc5_ - _loc3_ && param1 < _loc5_ + _loc3_)
            {
               return "↑";
            }
            if(param1 >= _loc5_ + _loc3_)
            {
               return "↗";
            }
         }
         if(param2 >= _loc6_ - _loc3_ && param2 < _loc6_ + _loc3_)
         {
            if(param1 < _loc5_)
            {
               return "←";
            }
            if(param1 >= _loc5_ - _loc3_ && param1 < _loc5_ + _loc3_)
            {
               return LangUtil.get("NEAR");
            }
            if(param1 >= _loc5_ + _loc3_)
            {
               return "→";
            }
         }
         if(param2 >= _loc6_ + _loc3_)
         {
            if(param1 < _loc5_)
            {
               return "↙";
            }
            if(param1 >= _loc5_ - _loc3_ && param1 < _loc5_ + _loc3_)
            {
               return "↓";
            }
            if(param1 >= _loc5_ + _loc3_)
            {
               return "↘";
            }
         }
         return LangUtil.get("NEAR");
      }
      
      public function set showOtherCharacter(param1:Boolean) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:Character = null;
         for(_loc2_ in this._characters)
         {
            _loc3_ = this._characters[_loc2_] as Character;
            _loc3_.setAnimationVisible(param1);
         }
      }
      
      public function isPlayerMyFriend(param1:int) : Boolean
      {
         return FriendChatManage.getInstance().isPlayerMyFriend(param1);
      }
      
      private function __confirmMovePlayerToWorldMap(param1:int) : void
      {
         API.gameKey.setKeyControl(-1,0);
         if(param1 == 1)
         {
            API.player.stopDoubleHeal();
            this.exeMovePlayerToMap(this._tempMovePlayerToMapWorldMap.useMeso);
         }
         this._tempMovePlayerToMapWorldMap = null;
      }
      
      public function showCharHpBar(param1:int, param2:Boolean = true) : void
      {
         var _loc3_:Character = this.getCharacter(param1);
         if(_loc3_ == null)
         {
            return;
         }
         _loc3_.showHpBar(param2);
      }
      
      public function MovePlayerWorldMap(param1:Object) : void
      {
         this.currMapPathFindObj = param1;
         UI.getInstance().openPathFindWindow(param1);
      }
      
      public function stopPathFindInMap() : void
      {
         if(API.world && API.player)
         {
            API.player.stopPathFindInMap();
         }
      }
      
      public function warfieldEnterCardEffect(param1:int, param2:Boolean) : void
      {
      }
      
      public function MovePlayerToMap(param1:int, param2:int = 0, param3:int = 0) : void
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         if(!API.gameKey.canPlayerMove())
         {
            return;
         }
         if(API.player.isDie)
         {
            API.ui.addNotice(LangUtil.get("CHARACTER_HANDLER_NOTICE_1"));
            return;
         }
         if(API.player.healPartnerId != 0 && API.player.movementAction == MovementAction.SIT1)
         {
            this._tempMovePalyerToMap = {
               "mapid":param1,
               "portalid":param2,
               "lifeid":param3
            };
            API.gameKey.setKeyControl(1,0);
            API.ui.showMessageDialog(LangUtil.get("CHARACTER_HANDLER_NOTICE_2"),API.stage,this.__confirmMovePalyerToMap,true,1 | 2);
            return;
         }
         if(param3 > 0)
         {
            _loc4_ = param3;
            if(param1 == Map.getInstance().data.id)
            {
               this.MovePlayerToNpc(_loc4_);
            }
            else
            {
               API.player.setWalkPathFindParam(_loc4_,param1);
            }
         }
         else if(param3 < 0)
         {
            _loc5_ = param3;
            if(param1 == Map.getInstance().data.id)
            {
               this.MovePlayerToMob(param1,-_loc5_);
            }
            else
            {
               API.player.setWalkPathFindParam(_loc5_,param1);
            }
         }
         else if(param1 == API.map.data.id)
         {
            API.ui.addNotice(LangUtilCore.get("NO_TRANSFER_IN_MAP"));
         }
         else
         {
            API.player.setWalkPathFindParam(0,param1);
         }
      }
      
      public function onBanghuiShowInfo(param1:Object) : void
      {
         var _loc2_:Character = this.getCharacter(param1.charId);
         if(_loc2_)
         {
            _loc2_.setBangHuiFlagStyle(param1.flagStyle,param1.banghuiName);
         }
      }
      
      public function maiDelayExplode(param1:int, param2:int, param3:Boolean) : void
      {
         var _loc4_:Character = this.getCharacter(param1);
         if(_loc4_)
         {
            _loc4_.maiDelayExplode(param2,param3);
         }
      }
      
      public function MovePlayerToNpc(param1:int) : void
      {
         if(!API.gameKey.canPlayerMove())
         {
            return;
         }
         if(API.player.isDie)
         {
            API.ui.addNotice(LangUtil.get("CHARACTER_HANDLER_NOTICE_1"));
            return;
         }
         if(API.player.healPartnerId != 0 && API.player.movementAction == MovementAction.SIT1)
         {
            this._tempMovePlayerToNPC = {"npcid":param1};
            API.gameKey.setKeyControl(1,0);
            API.ui.showMessageDialog(LangUtil.get("CHARACTER_HANDLER_NOTICE_2"),API.stage,this.__confirmMovePlayerToNPC,true,1 | 2);
            return;
         }
         API.guajiHandler.isStart = false;
         var _loc2_:int = StringTool.getNpcLocation(param1);
         var _loc3_:Point = StringTool.getNPCPosition(_loc2_,param1);
         if(_loc3_)
         {
            if(API.map.data.id == _loc2_)
            {
               this.pathFind(_loc3_.x,_loc3_.y,param1,true);
            }
            else
            {
               this.MovePlayerToMap(_loc2_,0,param1);
            }
         }
         else
         {
            UI.getInstance().addNotice(LangUtil.get("PATH_FIND_FAIL"));
         }
      }
      
      private function tickHealDouble(param1:Character, param2:int) : void
      {
         var _loc3_:Character = null;
         if(param1.healPartnerId != 0)
         {
            _loc3_ = this.getCharacter(param1.healPartnerId);
            if(Boolean(_loc3_) && _loc3_.healPartnerId != 0)
            {
               if(param1 == API.player && param1.healMain == false)
               {
                  param1.healMain = true;
                  _loc3_.healMain = false;
                  param1.healOriY = param1.y;
                  param1.healSinTime = 0;
               }
               if(param1.healMain)
               {
                  _loc3_.healMain = false;
                  param1.healSinTime += param2;
               }
               else if(!_loc3_.healMain)
               {
                  param1.healMain = true;
                  param1.healOriY = param1.y;
                  param1.healSinTime = 0;
               }
               if(param1.healMain)
               {
                  if(param1.healSinTime > HEAL_TIME_SIN)
                  {
                     param1.y = Math.floor(param1.healOriY - 8 * Math.sin((param1.healSinTime - HEAL_TIME_SIN) / 500));
                     _loc3_.y = param1.y;
                     if(param1.healSinTime >= HEAL_TIME_SIN + Math.PI * 500 * 3)
                     {
                        param1.healSinTime = 0;
                     }
                  }
               }
            }
         }
      }
      
      public function updatePaiHangTitle(param1:int, param2:Array) : void
      {
         var _loc3_:Character = this.getCharacter(param1);
         if(_loc3_)
         {
            _loc3_.updatePaiHangTitle(param2);
         }
      }
      
      public function showChengJiuTitle(param1:int, param2:String) : void
      {
         var _loc3_:Character = this.getCharacter(param1);
         if(_loc3_)
         {
            _loc3_.updateChengHao(param2);
         }
      }
      
      public function addExploreEffect(param1:Character, param2:Boolean) : void
      {
         var _loc3_:ExplodeEffect = param2 ? ExplodeEffect.getExplodeEffectSmall() : ExplodeEffect.getExplodeEffectBig();
         _loc3_.movieDO.x = param1.x;
         _loc3_.movieDO.y = param1.y;
         EffectHandler.getInstance().add(_loc3_);
         API.world.earthquake();
      }
      
      public function updateXieLunYanState(param1:int, param2:int) : void
      {
         var _loc3_:Character = param1 == -1 ? API.player : this.getCharacter(param1);
         if(_loc3_)
         {
            _loc3_.setXieLunYanState(param2);
         }
      }
      
      public function onForeignCharAllskillLevel(param1:int, param2:int) : void
      {
         var _loc3_:Character = this.getCharacter(param1);
         if(_loc3_)
         {
            _loc3_.setTotalSkillLevel(param2);
         }
      }
      
      public function get characters() : Dictionary
      {
         return this._characters;
      }
      
      public function updateCharacterShenQiStat(param1:int, param2:Array) : void
      {
         var _loc3_:Character = this.getCharacter(param1);
         if(_loc3_)
         {
            _loc3_.updateShenQiStat(param2);
         }
      }
      
      public function getCharacter(param1:int) : Character
      {
         var _loc2_:Character = null;
         if(World.getInstance().player.objectId == param1)
         {
            _loc2_ = World.getInstance().player;
         }
         else
         {
            _loc2_ = this._characters[param1];
         }
         return _loc2_;
      }
      
      private function __confirmMovePlayerToNPC(param1:int) : void
      {
         API.gameKey.setKeyControl(-1,0);
         if(param1 == 1)
         {
            API.player.stopDoubleHeal();
            this.MovePlayerToNpc(this._tempMovePlayerToNPC.npcid);
         }
         this._tempMovePlayerToNPC = null;
      }
      
      public function MovePlayerToMob(param1:int, param2:int) : void
      {
         var _loc4_:Point = null;
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         if(!API.gameKey.canPlayerMove())
         {
            return;
         }
         if(API.player.isDie)
         {
            API.ui.addNotice(LangUtilCore.get("WARNING_DEAD_NO_MOVEING"));
            return;
         }
         if(API.player.healPartnerId != 0 && API.player.movementAction == MovementAction.SIT1)
         {
            this._tempMovePlayerToMob = {
               "mapid":param1,
               "mobid":param2
            };
            API.gameKey.setKeyControl(1,0);
            API.ui.showMessageDialog(LangUtilCore.get("SHUANGXIU_ZHONGDUAN"),API.stage,this.__confirmMovePlayerToMob,true,1 | 2);
            return;
         }
         var _loc3_:Point = StringTool.getOneMobPostion(param1,param2);
         if(_loc3_)
         {
            if(API.map.data.id == param1)
            {
               _loc4_ = API.monsterHandler.getNearMonster(param2);
               if(_loc4_)
               {
                  this.pathFind(_loc4_.x,_loc4_.y,-param2,true);
               }
               else
               {
                  this.pathFind(_loc3_.x,_loc3_.y,-param2,true);
               }
            }
            else
            {
               this.MovePlayerToMap(param1,0,-param2);
            }
         }
         else
         {
            _loc5_ = ImgUtil.getImg(ImgType.Etc,"BossWang");
            _loc5_ = ObjectAccessor.getFromObject(_loc5_,"boss");
            param1 = 0;
            for each(_loc6_ in _loc5_)
            {
               if(ObjectAccessor.getFromObject(_loc6_,"mobid") == param2)
               {
                  param1 = ObjectAccessor.getFromObject(_loc6_,"mapid");
                  break;
               }
            }
            if(param1 != 0)
            {
               this.MovePlayerToMap(param1);
            }
            else
            {
               API.ui.addNotice(LangUtil.get("CHARACTERHANDLER_FAIL"));
            }
         }
      }
      
      public function getColorNumMai(param1:int) : ColorNumber
      {
         return new ColorNumber(param1,ColorNumber.NoBlue0);
      }
      
      public function exeMovePlayerToMap(param1:Boolean) : void
      {
         if(this.currMapPathFindObj == null)
         {
            return;
         }
         if(API.player.isDie)
         {
            API.ui.addNotice(LangUtil.get("CHARACTER_HANDLER_NOTICE_1"));
            return;
         }
         if(API.player.healPartnerId != 0 && API.player.movementAction == MovementAction.SIT1)
         {
            this._tempMovePlayerToMapWorldMap = {"useMeso":param1};
            API.gameKey.setKeyControl(1,0);
            API.ui.showMessageDialog(LangUtil.get("CHARACTER_HANDLER_NOTICE_2"),API.stage,this.__confirmMovePlayerToWorldMap,true,1 | 2);
            return;
         }
         if(param1)
         {
            if(this.currMapPathFindObj.mapid == API.map.data.id)
            {
               API.ui.addNotice(LangUtil.get("CHARACTER_HANDLER_NOTICE_3"));
            }
            else
            {
               Client.getInstance().requestMoveToMapPortal(this.currMapPathFindObj.mapid,int(this.currMapPathFindObj.portalId) || 0,param1);
            }
         }
         else
         {
            this.MovePlayerToMap(this.currMapPathFindObj.mapid);
         }
      }
      
      public function pathFind(param1:Number, param2:Number, param3:int = 0, param4:Boolean = false) : void
      {
         API.player.pathFind(param1,param2,param3,param4);
      }
      
      public function onUpdateMaiExplodedCount(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:Character = this.getCharacter(param1);
         if(_loc4_)
         {
            _loc4_.setMaiExploedCount(param2,param3);
         }
      }
   }
}

