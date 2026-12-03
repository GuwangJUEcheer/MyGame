package com.mxw.game.world.handlers
{
   import com.mxw.common.API;
   import com.mxw.common.data.CharacterConfig;
   import com.mxw.common.gameCommon.KeyDef;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ArrayAD;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.GeneralInternalLoading;
   import com.mxw.data.utils.DataProtector;
   import com.mxw.game.client.Client;
   import com.mxw.game.client.DataCenter;
   import com.mxw.game.ui.UI;
   import com.mxw.game.world.World;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Character;
   import com.mxw.roles.Flag;
   import com.mxw.roles.MarryTable;
   import com.mxw.roles.Monster;
   import com.mxw.roles.NPC;
   import com.mxw.roles.Pet;
   import com.mxw.roles.enums.MovementAction;
   
   public class TargetHandler extends AbstractHandler
   {
      
      public static const CAPTURE_TIME:int = 5000;
      
      public var timeLeftCapturePet:int;
      
      private var _petTarget:AbstractLifeObject;
      
      private var _toBuff:Boolean = false;
      
      private var captureLoading:GeneralInternalLoading;
      
      private var _toAttackAnemy:Boolean;
      
      public var nowCapturingPet:Boolean = false;
      
      private var _viewTarget:AbstractLifeObject;
      
      public var _mouseOverTarget:AbstractLifeObject;
      
      public var toCapturePet:Boolean = false;
      
      private var _dataProtector:DataProtector = new DataProtector(2,[-1,-1]);
      
      private var _curTarget:AbstractLifeObject;
      
      public var captureTarget:Monster;
      
      private var _sTargets:Array;
      
      public function TargetHandler()
      {
         super();
      }
      
      public static function getInstance() : TargetHandler
      {
         return InstanceManager.createSingletonInstance(TargetHandler);
      }
      
      public function getSpouseTarget() : AbstractLifeObject
      {
         var _loc1_:AbstractLifeObject = null;
         var _loc2_:Object = {};
         var _loc3_:int = this.getNextSpouseTarget(_loc2_);
         if(_loc3_ != 0)
         {
            if(_loc2_.isPlayer)
            {
               return CharacterHandler.getInstance().getCharacter(_loc3_);
            }
            return MonsterHandler.getInstance().getMonsterById(_loc3_);
         }
         return null;
      }
      
      public function get mouseOverTarget() : AbstractLifeObject
      {
         return this._mouseOverTarget;
      }
      
      public function getSpouse() : Character
      {
         var _loc1_:int = DataCenter.getInstance().spouseId;
         if(_loc1_ == 0)
         {
            return null;
         }
         return CharacterHandler.getInstance().getCharacter(_loc1_);
      }
      
      public function showNoAttackFlagMsg(param1:Flag) : void
      {
         var _loc2_:String = null;
         if(DataCenter.getInstance().guildId == 0)
         {
            _loc2_ = LangUtil.get("TARGETHANDLER_NOTICE_5");
         }
         else if(FlagHandler.getInstance().timeToFlagFighting > 0)
         {
            _loc2_ = LangUtil.get("TARGETHANDLER_NOTICE_6");
         }
         else if(!param1.isOwnChannel())
         {
            _loc2_ = CN.replaceString(LangUtil.get("TARGETHANDLER_NOTICE_7"),param1.info.channel);
         }
         else if(param1.guildId == DataCenter.getInstance().guildId)
         {
            _loc2_ = LangUtil.get("TARGETHANDLER_NOTICE_8");
         }
         else if(DataCenter.getInstance().stats.level < 45)
         {
            _loc2_ = LangUtil.get("TARGETHANDLER_NOTICE_9");
         }
         if(_loc2_ != null)
         {
            UI.getInstance().addNotice(_loc2_);
         }
      }
      
      public function get defaultSkill() : int
      {
         return this._dataProtector.readIndex(1);
      }
      
      public function setDefaultSkill(param1:int, param2:Boolean = true) : void
      {
         if(this.defaultSkill != param1)
         {
            this._dataProtector.writeIndex(1,param1);
            API.ui.content.menuPane.setDefaultSkill(KeyDef.KEY_TYPE_SKILL,this.defaultSkill);
            if(UI.getInstance().content.guajiWindow)
            {
               UI.getInstance().content.guajiWindow.setSelectedSkill(this.defaultSkill);
            }
            if(param2)
            {
               CharacterConfig.getInstance().updateDefaultSkill(this.defaultSkill);
               CharacterConfig.getInstance().synch();
            }
         }
      }
      
      public function get petTarget() : AbstractLifeObject
      {
         var _loc1_:Pet = PetHandler.getInstance().myPet;
         if(Boolean(API.map.nowInJingji) || Boolean(!_loc1_) || Boolean(API.player.isDie) || Boolean(API.player.isDarkSight))
         {
            return null;
         }
         if(API.skillHandler.isFiredNotReplay())
         {
            return null;
         }
         var _loc2_:int = _loc1_.curSkillID;
         var _loc3_:int = SkillHandler.getInstance().getPetSkillState(_loc2_);
         if(_loc3_ == 1)
         {
            return World.getInstance().player;
         }
         if(_loc3_ == -1)
         {
            if(!Config.openPetAttack && this._petTarget is Character)
            {
               return null;
            }
            return this._petTarget;
         }
         return null;
      }
      
      private function canCaptureStartNow() : Boolean
      {
         var _loc1_:Boolean = Math.abs(API.player.x - this.captureTarget.x) < 100 && Math.abs(API.player.y - this.captureTarget.y) < 100;
         var _loc2_:Boolean = (MovementAction.STAND == API.player.movementAction || MovementAction.WALK == API.player.movementAction) && Boolean(API.player.grounded) && Boolean(API.player.landed) && API.player.currFoothold != null;
         return _loc1_ && _loc2_;
      }
      
      public function set mouseOverTarget(param1:AbstractLifeObject) : void
      {
         if(this.mouseOverTarget)
         {
            this.mouseOverTarget.showMouseOverEffect(false);
            CursorManager.getInstance().hideCurrentCursor();
         }
         this._mouseOverTarget = param1;
         if(this.mouseOverTarget)
         {
            this.mouseOverTarget.showMouseOverEffect(true);
         }
      }
      
      private function getNextSpouseTarget(param1:Object) : int
      {
         var _loc2_:STargetInfo = null;
         var _loc3_:int = 0;
         if(this._sTargets != null && this._sTargets.length > 0)
         {
            _loc2_ = this._sTargets[this._sTargets.length - 1];
            param1["isPlayer"] = _loc2_.isPlayer;
            _loc3_ = _loc2_.oid;
         }
         else
         {
            _loc3_ = 0;
         }
         return _loc3_;
      }
      
      public function positionCaptureLoading() : void
      {
         if(this.nowCapturingPet && Boolean(this.captureLoading))
         {
            this.captureLoading.x = Config.STAGE_WIDTH / 2;
            this.captureLoading.y = Config.STAGE_HEIGHT / 2;
         }
      }
      
      public function set defaultSkill(param1:int) : void
      {
         this.setDefaultSkill(param1);
      }
      
      public function get viewTarget() : AbstractLifeObject
      {
         return this._viewTarget;
      }
      
      public function set petTarget(param1:AbstractLifeObject) : void
      {
         this._petTarget = param1;
      }
      
      public function get toAttackAnemy() : Boolean
      {
         return this._toAttackAnemy;
      }
      
      public function checkMemory() : Boolean
      {
         return this._dataProtector.checkMemory();
      }
      
      public function cancelTarget() : void
      {
         this.viewTarget = null;
         this.curTarget = null;
         var _loc1_:* = UI.getInstance().content;
         _loc1_.setDOShow2(_loc1_.detailsWindow,false);
      }
      
      public function set viewTarget(param1:AbstractLifeObject) : void
      {
         if(this._viewTarget == param1 || param1 == World.getInstance().player || param1 is Character && (param1 as Character).isDarkSight)
         {
            return;
         }
         var _loc2_:AbstractLifeObject = this._viewTarget;
         this._viewTarget = param1;
         if(_loc2_)
         {
            _loc2_.showViewTargetEffect(false);
         }
         if(this._viewTarget)
         {
            this._viewTarget.showViewTargetEffect(true);
         }
         if(param1 is Character)
         {
            API.client.requestTargetCharacterInfo(param1.objectId);
         }
         else if(param1 is Monster)
         {
            API.client.requestTargetMonsterInfo(param1.objectId);
         }
         else if(param1 is NPC)
         {
            (param1 as NPC).showDetailWindowOnMe();
         }
         else if(param1 is Flag)
         {
            API.client.requestTargetFlagInfo(param1.objectId);
         }
         else if(param1 is MarryTable)
         {
            (param1 as MarryTable).showDetailWindowOnMe();
         }
         if(param1 == null)
         {
            API.ui.content.setDOShow2(API.ui.content.detailsWindow,false);
         }
      }
      
      public function setCurTarget(param1:AbstractLifeObject, param2:Boolean = false) : void
      {
         if(this._curTarget)
         {
            this._curTarget.selected = false;
         }
         this._curTarget = param1;
         if(this._curTarget)
         {
            this._curTarget.selected = true;
         }
         else
         {
            this.petTarget = null;
            this.viewTarget = null;
         }
         this.toAttackAnemy = param2;
      }
      
      private function checkCanCaptrueStart() : void
      {
         if(this.canCaptureStartNow())
         {
            this.startCapturePetNow();
         }
         if(!API.player.player_nowPathFinding)
         {
            this.cancelCapture();
         }
      }
      
      public function gotoCapturePet(param1:Monster) : void
      {
         API.guajiHandler.isStart = false;
         this.setCurTarget(param1,false);
         this.toAttackAnemy = false;
         this.toCapturePet = true;
         this.captureTarget = param1;
         if(API.player.healPartnerId != 0 && API.player.movementAction == MovementAction.SIT1)
         {
            API.gameKey.setKeyControl(1,0);
            API.ui.showMessageDialog(LangUtil.get("TARGETHANDLER_NOTICE_2"),API.stage,this.__confirm,true,1 | 2);
         }
         if(this.canCaptureStartNow())
         {
            this.startCapturePetNow();
         }
         else
         {
            API.player.pathFind(this.captureTarget.x,this.captureTarget.y);
         }
      }
      
      public function get buffSkill() : int
      {
         return this._dataProtector.readIndex(0);
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:* = 0;
         var _loc3_:STargetInfo = null;
         if(this._sTargets != null)
         {
            _loc2_ = int(this._sTargets.length - 1);
            while(_loc2_ > -1)
            {
               _loc3_ = this._sTargets[_loc2_];
               _loc3_.cd -= param1;
               if(_loc3_.cd < 0)
               {
                  this._sTargets.splice(_loc2_,1);
               }
               _loc2_--;
            }
         }
         if(this.mouseOverTarget)
         {
            if(!this.mouseOverTarget.getInteractivePNG().bitmapHitTest())
            {
               this.mouseOverTarget = null;
            }
         }
         if(this.toCapturePet)
         {
            if(this.captureTarget == null)
            {
               this.toCapturePet = false;
            }
            else if(!API.player.player_nowPathFinding)
            {
               this.checkCanCaptrueStart();
            }
            else if(this.canCaptureStartNow())
            {
               this.startCapturePetNow();
            }
         }
         else if(this.nowCapturingPet)
         {
            if(!this.checkPetMonsterInSafeArea())
            {
               API.ui.addNotice(LangUtil.get("TARGETHANDLER_NOTICE_1"));
               this.cancelCapture();
            }
            else if(API.player.movementAction != MovementAction.STAND)
            {
               this.cancelCapture();
            }
            else
            {
               this.timeLeftCapturePet -= param1;
               if(this.timeLeftCapturePet <= 0)
               {
                  Client.getInstance().requestCatchPet(this.captureTarget.objectId);
                  this.cancelCapture();
               }
               else if(this.captureLoading)
               {
                  this.captureLoading.percent = Math.floor(100 - this.timeLeftCapturePet * 100 / CAPTURE_TIME);
               }
            }
         }
      }
      
      public function set toAttackAnemy(param1:Boolean) : void
      {
         this._toAttackAnemy = param1;
         if(param1)
         {
            if(this._curTarget)
            {
               this.petTarget = this._curTarget;
            }
         }
      }
      
      public function addSpouseTarget(param1:int, param2:Boolean = false) : void
      {
         var _loc3_:Array = null;
         if(this._sTargets == null)
         {
            this._sTargets = [];
         }
         _loc3_ = this._sTargets;
         var _loc4_:Array = ArrayAD.filterArray(_loc3_,{"oid":param1});
         if(_loc4_.length < 1)
         {
            _loc3_.push(new STargetInfo(param1,2000,param2));
         }
         else
         {
            _loc4_[0]["cd"] = 2000;
         }
      }
      
      public function checkPetMonsterInSafeArea() : Boolean
      {
         return Math.abs(API.player.x - this.captureTarget.x) < 200 && Math.abs(API.player.y - this.captureTarget.y) < 200;
      }
      
      public function clear() : void
      {
         this.cancelCapture();
         this.mouseOverTarget = null;
         this.viewTarget = null;
         this.setCurTarget(null);
         this._toAttackAnemy = false;
      }
      
      public function canAttackFlag(param1:Flag) : Boolean
      {
         if(FlagHandler.getInstance().timeToFlagFighting > 0)
         {
            return false;
         }
         if(!param1.isOwnChannel())
         {
            return false;
         }
         if(DataCenter.getInstance().guildId == 0)
         {
            return false;
         }
         if(param1.guildId == DataCenter.getInstance().guildId)
         {
            return false;
         }
         if(DataCenter.getInstance().stats.level < 45)
         {
            return false;
         }
         return true;
      }
      
      public function stopEverything() : void
      {
         this.toAttackAnemy = false;
         this.toBuff = false;
         this.cancelCapture();
         GuajiHandler.getInstance().isStart = false;
         PathPindingGuajiHandler.getInstance().stop();
         World.getInstance().player.stopPathFind();
         if(World.getInstance().player.movementAction == MovementAction.SIT0)
         {
            HealHandler.getInstance().requestHealStop();
         }
         BgFlagHandler.getInstance().stopPicking();
      }
      
      public function startCapturePetNow() : void
      {
         var _loc1_:Character = API.player;
         _loc1_.stopPathFind();
         _loc1_.setMovementAction(MovementAction.STAND);
         _loc1_.setVelocity({
            "x":0,
            "y":0
         });
         this.toCapturePet = false;
         this.timeLeftCapturePet = CAPTURE_TIME;
         this.nowCapturingPet = true;
         if(!this.captureLoading)
         {
            this.captureLoading = new GeneralInternalLoading();
         }
         this.captureLoading.text = LangUtil.get("TARGETHANDLER_NOTICE_3");
         this.captureLoading.percent = 0;
         API.stage.addChild(this.captureLoading);
         this.positionCaptureLoading();
      }
      
      public function set toBuff(param1:Boolean) : void
      {
         this._toBuff = param1;
      }
      
      private function __confirm(param1:int) : void
      {
         API.gameKey.setKeyControl(-1,0);
         if(param1 == 1)
         {
            API.player.stopDoubleHeal();
            this.gotoCapturePet(this.captureTarget);
         }
         else
         {
            this.cancelCapture();
         }
      }
      
      public function set curTarget(param1:AbstractLifeObject) : void
      {
         this.setCurTarget(param1,this.toAttackAnemy);
      }
      
      public function failToCapture() : void
      {
         if(this.nowCapturingPet)
         {
            API.ui.addNotice(LangUtil.get("TARGETHANDLER_NOTICE_4"));
         }
         this.cancelCapture();
      }
      
      public function cancelCapture() : void
      {
         if(this.toCapturePet || this.nowCapturingPet)
         {
            this.toCapturePet = false;
            this.captureTarget = null;
            this.nowCapturingPet = false;
            this.timeLeftCapturePet = 0;
            if(this.captureLoading)
            {
               API.stage.removeChild(this.captureLoading);
               this.captureLoading = null;
            }
         }
      }
      
      public function get toBuff() : Boolean
      {
         return this._toBuff;
      }
      
      public function get curTarget() : AbstractLifeObject
      {
         return this._curTarget;
      }
      
      public function set buffSkill(param1:int) : void
      {
         this._dataProtector.writeIndex(0,param1);
      }
   }
}

class STargetInfo
{
   
   public var cd:int;
   
   public var oid:int;
   
   public var isPlayer:Boolean;
   
   public function STargetInfo(param1:int, param2:int, param3:Boolean)
   {
      super();
      this.oid = param1;
      this.cd = param2;
      this.isPlayer = param3;
   }
}
