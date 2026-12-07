package com.mxw.game.world.handlers
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ConsumeData;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.data.skills.PetSkillConst;
   import com.mxw.common.gameCommon.KeyDef;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.DisplayUtil;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.gameCommon.utils.TimeAD;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.LangUtilCore;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.tools.colorEffect.Darkness;
   import com.mxw.common.tools.colorEffect.InverseColor;
   import com.mxw.data.AttackColor;
   import com.mxw.data.CharacterStats;
   import com.mxw.data.SkillReqTable;
   import com.mxw.data.buff.CocoBuffStat;
   import com.mxw.data.buff.CocoBuffStatList;
   import com.mxw.data.buff.SystemBuffStat;
   import com.mxw.data.buff.SystemBuffType;
   import com.mxw.data.enums.CocoBuffStatType;
   import com.mxw.data.foreigneffect.ForeignEffectInfo;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.data.utils.DataProtector;
   import com.mxw.game.client.Client;
   import com.mxw.game.client.DataCenter;
   import com.mxw.game.ui.UI;
   import com.mxw.game.world.World;
   import com.mxw.map.Map;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Character;
   import com.mxw.roles.Flag;
   import com.mxw.roles.Monster;
   import com.mxw.roles.Pet;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import com.mxw.roles.numericalValue.FightValue;
   import com.mxw.skills.PetSkill;
   import com.mxw.skills.SkillExecute;
   import com.mxw.skills.skills.AbstractAttackSkill;
   import com.mxw.skills.skills.CommonAttack;
   import com.mxw.skills.skills.SkillFactory;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.controls.muyedazhan.MuYeDaZhanManager;
   import com.mxw.uifl.utils.TraceUtil;
   import flash.display.Graphics;
   import flash.display.MovieClip;
   import flash.utils.Dictionary;
   import flash.utils.setTimeout;
   
   public class SkillHandler extends AbstractHandler
   {
      
      private var _isSLJPlaying:Boolean = false;
      
      private var buffs:Object = new Object();
      
      public var addedSLJRate:int = 0;
      
      public const FLAG_FIGHT_BUFF_ID:int = 10000150;
      
      private var _sljEffect:FrameQueueAnimation;
      
      public const SYS_BUFF_BASE_ID:int = 10000000;
      
      private var _buffSlowFactors:Object = new Object();
      
      private var itemCoolMap:Dictionary = new Dictionary();
      
      private var skillCoolMap:Dictionary = new Dictionary();
      
      private var _skillExecute:SkillExecute;
      
      public const FLAG_BUFF_BASE_ID:int = 10000200;
      
      private var _dataProtector:DataProtector = new DataProtector(4,[1,0,0,0]);
      
      public const PVP_BUFF_BASE_ID:int = 10000100;
      
      private var _fired_not_replay_count:int = 0;
      
      private var pastTime:int;
      
      public function SkillHandler()
      {
         super();
         this._skillExecute = SkillExecute.getInstance();
      }
      
      public static function getInstance() : SkillHandler
      {
         return InstanceManager.createSingletonInstance(SkillHandler);
      }
      
      public function removeAllBuffs() : void
      {
         var _loc2_:String = null;
         var _loc1_:Array = [];
         for(_loc2_ in this.buffs)
         {
            _loc1_.push(_loc2_);
         }
         this.cancelBuff(_loc1_);
         API.ui.content.buffPanel.removeAllBuffs();
      }
      
      public function showOtherPlayerEffect(param1:ForeignEffectInfo) : void
      {
      }
      
      public function petCanFire(param1:Pet, param2:AbstractLifeObject) : Boolean
      {
         var _loc3_:int = param1.curSkillID;
         if(PetSkill.canReachTarget(_loc3_,param1,param2))
         {
            Util.CE_Init();
            if(!this.isCooling(_loc3_))
            {
               Util.CE_Check();
               return true;
            }
            return false;
         }
         return false;
      }
      
      public function getPetSkillState(param1:int) : int
      {
         var _loc2_:String = SkillDataTool.getPetSkillEffectType(param1);
         var _loc3_:CharacterStats = DataCenter.getInstance().stats;
         if(_loc2_ == "cure_mp")
         {
            if(_loc3_.mp < _loc3_.maxMp)
            {
               return 1;
            }
            return 0;
         }
         if(_loc2_ == "cure_hp")
         {
            if(_loc3_.hp < _loc3_.maxHp)
            {
               return 1;
            }
            return 0;
         }
         return -1;
      }
      
      public function removeFlagBuff(param1:int, param2:int) : void
      {
         UI.getInstance().content.buffPanel.removeBuff(this.FLAG_BUFF_BASE_ID + param1 + param2);
      }
      
      public function getRingSkillDesc(param1:int, param2:int) : String
      {
         var _loc9_:int = 0;
         var _loc3_:String = StringTool.getSkillString(param1);
         var _loc4_:int = SkillDataTool.getSkillType(param1);
         var _loc5_:String = _loc4_ == 0 ? LangUtil.get("PEISKILLITEMRENDERER_ZHU_DONG_SKILL") : LangUtil.get("PEISKILLITEMRENDERER_BEI_DONG_SKILL");
         var _loc6_:String = DataCenter.getInstance().getSkillDesc(param1,param2);
         var _loc7_:String = "";
         if(_loc4_ == 0)
         {
            _loc9_ = SkillDataTool.getSkillCooltime(param1,param2);
            _loc7_ = "\r" + LangUtil.get("SKILL_TOOLTIP_CD") + TimeAD.seconds2DayHourMinute(_loc9_ / 1000);
         }
         else
         {
            _loc6_ = _loc6_.replace("\n分享比例","\r分享比例");
         }
         return _loc3_ + "(" + param2 + LangUtil.get("COMMON_JI") + ")" + _loc5_ + "\r" + _loc6_ + _loc7_;
      }
      
      public function hasBuff(param1:int) : Boolean
      {
         return this.buffs[param1] == 1 || this.buffs[param1] == 2;
      }
      
      public function get isYuedu() : Boolean
      {
         return this._dataProtector.readIndex(2) == 1;
      }
      
      public function upgradeSkill(param1:int) : void
      {
         Client.getInstance().requestSkillLevelUp(param1);
      }
      
      public function isFiredNotReplay() : Boolean
      {
         if(this.fired_not_replay_count > 3)
         {
            return true;
         }
         return false;
      }
      
      public function get cooltimeParam() : Number
      {
         return this._dataProtector.readNumber(0);
      }
      
      public function removeSysBuff(param1:int) : void
      {
         UI.getInstance().content.buffPanel.removeBuff(this.SYS_BUFF_BASE_ID + param1);
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         var _loc4_:KuaFuManager = null;
         var _loc5_:Character = null;
         var _loc6_:Character = null;
         Job0.tick();
         API.ui.content.buffPanel.tick(param1);
         for(_loc2_ in this.skillCoolMap)
         {
            this.skillCoolMap[_loc2_].remainingTime -= param1;
            _loc3_ = int(this.skillCoolMap[_loc2_].totalTime);
            API.ui.content.menuPane.setCoolDownEffect(KeyDef.KEY_TYPE_SKILL,_loc2_,this.skillCoolMap[_loc2_].remainingTime,_loc3_);
            API.ui.content.menuPane.setCoolDownEffect(KeyDef.KEY_TYPE_PET_SKILL,_loc2_,this.skillCoolMap[_loc2_].remainingTime,_loc3_);
            if(this.skillCoolMap[_loc2_].remainingTime <= 0)
            {
               this.skillCoolMap[_loc2_] = null;
               delete this.skillCoolMap[_loc2_];
            }
         }
         _loc4_ = KuaFuManager.getInstance();
         for(_loc2_ in this.itemCoolMap)
         {
            this.itemCoolMap[_loc2_].remainingTime -= param1;
            _loc3_ = int(this.itemCoolMap[_loc2_].totalTime);
            API.ui.content.menuPane.setCoolDownEffect(KeyDef.KEY_TYPE_CONSUME,_loc2_,this.itemCoolMap[_loc2_].remainingTime,_loc3_);
            if(API.ui.content.itemFrame)
            {
               API.ui.content.itemFrame.setCoolDownEffect(_loc2_,this.itemCoolMap[_loc2_].remainingTime,_loc3_);
            }
            if(_loc4_.isInKuaFuBattle)
            {
               _loc4_.setCoolDownEffect(_loc2_,this.itemCoolMap[_loc2_].remainingTime,_loc3_);
            }
            if(this.itemCoolMap[_loc2_].remainingTime <= 0)
            {
               this.itemCoolMap[_loc2_] = null;
               delete this.itemCoolMap[_loc2_];
            }
         }
         if(API.player)
         {
            this._skillExecute.tick(param1);
         }
         if(API.targetHandler.petTarget)
         {
            if(DisplayUtil.outOfStage(API.targetHandler.petTarget))
            {
               API.targetHandler.petTarget = null;
            }
         }
         if(UI.getInstance().content.lianzhanMC)
         {
            UI.getInstance().content.lianzhanMC.tick(param1);
         }
         if(this.hasBuff(CocoBuffStatType.STUN))
         {
            _loc5_ = World.getInstance().player;
            if(_loc5_.isGPathFinding())
            {
               _loc5_.stopPathFind();
            }
            TargetHandler.getInstance().toAttackAnemy = false;
            if(_loc5_.climbing)
            {
               _loc5_.climbing = false;
               _loc5_.grounded = false;
            }
         }
         if(this._isSLJPlaying && this._sljEffect != null)
         {
            this._sljEffect.tick(param1);
         }
         this.pastTime += param1;
         if(this.pastTime > 3000)
         {
            this.pastTime = 0;
            _loc6_ = API.player;
            if(_loc6_.currFoothold != null)
            {
               _loc6_.resetPositionByFoothold();
            }
         }
      }
      
      public function onUpateShuxingState(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc6_:Object = null;
         var _loc7_:Object = null;
         if(param2 <= 0)
         {
            UI.getInstance().content.buffPanel.removeBuff(param1);
            delete this.buffs[param1];
         }
         else
         {
            _loc4_ = StringTool.getItemString(param1);
            _loc5_ = StringTool.getItemString(param1,"desc");
            _loc6_ = PicTool.getItemPic(param1);
            _loc7_ = {
               "skillId":param1,
               "name":_loc4_,
               "remainTime":param2,
               "totalTime":param3,
               "desc":_loc5_,
               "icon":_loc6_
            };
            UI.getInstance().content.buffPanel.autoRemove = false;
            UI.getInstance().content.buffPanel.addBuff(_loc7_);
            this.buffs[param1] = 2;
         }
      }
      
      public function set isYuedu(param1:Boolean) : void
      {
         this._dataProtector.writeIndex(2,param1 ? 1 : 0);
      }
      
      public function isPlayerLoseMp() : Boolean
      {
         var _loc1_:Boolean = this.hasBuff(CocoBuffStatType.LOSE_MP);
         return _loc1_ || this.hasBuff(CocoBuffStatType.TIAN_ZHAO);
      }
      
      public function set fired_not_replay_count(param1:int) : void
      {
         this._fired_not_replay_count = param1;
         if(this._fired_not_replay_count < 0)
         {
            this._fired_not_replay_count = 0;
         }
      }
      
      public function checkMemory() : Boolean
      {
         return this._dataProtector.checkMemory();
      }
      
      public function set cooltimeParam(param1:Number) : void
      {
         this._dataProtector.writeNumber(0,param1);
      }
      
      public function applyOtherPlayerBuff(param1:int, param2:CocoBuffStatList) : void
      {
         var _loc3_:CocoBuffStat = null;
         var _loc4_:int = 0;
         var _loc5_:Boolean = false;
         var _loc7_:Array = null;
         var _loc8_:Pet = null;
         var _loc6_:Character = CharacterHandler.getInstance().getCharacter(param1);
         if(!_loc6_)
         {
            return;
         }
         for each(_loc3_ in param2)
         {
            _loc4_ = _loc3_.skillId;
            _loc5_ = _loc4_ < 1000;
            switch(_loc3_.type)
            {
               case CocoBuffStatType.DARKSIGHT:
                  _loc6_.isDarkSight = true;
                  _loc7_ = PetHandler.getInstance().getPets(param1);
                  for each(_loc8_ in _loc7_)
                  {
                     _loc8_.isDarkSight = true;
                  }
                  if(TargetHandler.getInstance().viewTarget == _loc6_)
                  {
                     TargetHandler.getInstance().viewTarget = null;
                  }
                  break;
               case CocoBuffStatType.TIAN_ZHAO:
               case CocoBuffStatType.LOSE_JUMP:
               case CocoBuffStatType.LOSE_EQ_ATK:
               case CocoBuffStatType.LOSE_EQ_DEF:
               case CocoBuffStatType.LOSE_MP:
               case CocoBuffStatType.SEAL:
               case CocoBuffStatType.PET_SEAL:
               case CocoBuffStatType.STUN:
               case CocoBuffStatType.POISON:
               case CocoBuffStatType.REDUCE_ATK:
               case CocoBuffStatType.REDUCE_DEF:
               case CocoBuffStatType.REDUCE_BSK:
               case CocoBuffStatType.REDUCE_AVD:
               case CocoBuffStatType.REDUCE_ATK_SPEED:
               case CocoBuffStatType.ATK_BUFF:
               case CocoBuffStatType.YUE_DU:
                  _loc6_.addDebuffIcon(_loc4_,_loc3_.type,_loc5_,_loc3_.duration);
                  break;
               case CocoBuffStatType.ADD_ATK:
               case CocoBuffStatType.ADD_DEF:
               case CocoBuffStatType.ADD_BSK:
               case CocoBuffStatType.ADD_AVD:
                  break;
               case CocoBuffStatType.ADD_ATK_SPEED:
                  Darkness.applyTo(_loc6_.characterAnimation,0.25);
                  break;
               case CocoBuffStatType.CURE_HP_BUFF:
               case CocoBuffStatType.CURE_MP_BUFF:
            }
         }
      }
      
      public function getWalkSpeedFactor() : Number
      {
         var _loc2_:Number = Number(NaN);
         var _loc1_:Number = 101;
         for each(_loc2_ in this._buffSlowFactors)
         {
            if(_loc2_ < _loc1_)
            {
               _loc1_ = _loc2_;
            }
         }
         if(_loc1_ > 100)
         {
            _loc1_ = 1;
         }
         return FightValue.walkSpeedFactor * _loc1_;
      }
      
      public function canAttack(param1:AbstractLifeObject, param2:Boolean = true) : Boolean
      {
         var _loc3_:Boolean = false;
         var _loc4_:Character = null;
         if(Boolean(param1) && param1 is Monster && (param1 as Monster).spawnInfo.attackedByMob)
         {
            return false;
         }
         if(!param1 || DisplayUtil.outOfStage(param1,false))
         {
            return false;
         }
         if(param1 is Monster && !(param1 as Monster).isPetMonster)
         {
            _loc3_ = Boolean(param1["outerBodyRect"]) && !(param1 as Monster).isDie;
         }
         else if(param1 is Character)
         {
            _loc4_ = param1 as Character;
            _loc3_ = !_loc4_.isDead() && _loc4_.objectId != World.getInstance().player.objectId;
            if(param2)
            {
               _loc3_ &&= !_loc4_.isDarkSight;
            }
            _loc3_ &&= PVPHandler.getInstance().canAttackPlayer(param1 as Character);
         }
         else if(param1 is Flag)
         {
            _loc3_ = TargetHandler.getInstance().canAttackFlag(param1 as Flag);
         }
         return _loc3_;
      }
      
      public function fireSkill(param1:int) : void
      {
         if(this.isFiredNotReplay())
         {
            return;
         }
         if(this.hasBuff(CocoBuffStatType.STUN))
         {
            return;
         }
         API.player.stopPathFind();
         if(param1 != Job0.autoBuff1 && param1 != Job0.autoBuff2)
         {
            HealHandler.getInstance().requestHealStop();
            API.player.stopHeal();
         }
         SkillFactory.getInstance().getSkill(param1).fire();
      }
      
      public function setSkillCooltime(param1:int, param2:Number, param3:Number = 0) : void
      {
         if(param2 > 0)
         {
            if(param1 != 4009)
            {
               param2 = this.cooltimeParam * param2;
            }
            if(param3 == 0)
            {
               param3 = param2;
            }
            this.skillCoolMap[param1] = {
               "remainingTime":param2,
               "totalTime":param3
            };
         }
      }
      
      public function cancelSkillCooltime(param1:int) : void
      {
         API.ui.content.menuPane.setCoolDownEffect(KeyDef.KEY_TYPE_SKILL,param1,0,1);
         API.ui.content.menuPane.setCoolDownEffect(KeyDef.KEY_TYPE_PET_SKILL,param1,0,1);
         if(this.skillCoolMap[param1])
         {
            this.skillCoolMap[param1] = null;
            delete this.skillCoolMap[param1];
         }
      }
      
      public function setSkillPublicCooltime(param1:int, param2:Number) : void
      {
         if(param2 > 0)
         {
            param2 = this.cooltimeParam * param2;
            this.skillCoolMap[param1] = {
               "remainingTime":param2,
               "totalTime":param2
            };
         }
      }
      
      public function getCooltimeByCoolType(param1:int) : Object
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         for(_loc2_ in this.itemCoolMap)
         {
            _loc3_ = new ConsumeData(_loc2_).coolType;
            if(_loc3_ == param1 && _loc3_ != 0)
            {
               return this.itemCoolMap[_loc2_];
            }
         }
         return null;
      }
      
      public function stopSLJEffect() : void
      {
         this._isSLJPlaying = false;
      }
      
      public function set autoUpgradeSkill(param1:Boolean) : void
      {
         var _loc2_:DataCenter = null;
         var _loc3_:SkillInfo = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         if(param1 && !this.autoUpgradeSkill)
         {
            _loc2_ = DataCenter.getInstance();
            for each(_loc3_ in _loc2_.getSkillInfoList())
            {
               _loc4_ = SkillReqTable.getSkillReqLevel(_loc3_.skillLevel + 1);
               _loc5_ = SkillReqTable.getSkillReqBreath(_loc3_.skillLevel + 1,_loc3_.id);
               _loc6_ = SkillReqTable.getSkillReqCoins(_loc3_.skillLevel + 1,_loc3_.id);
               if(_loc3_.id != 0 && _loc3_.skillLevel > 0 && _loc3_.masterLevel >= _loc5_ && _loc2_.stats.level >= _loc4_ && _loc2_.cocoNuts >= _loc6_)
               {
                  setTimeout(this.upgradeSkill,100,_loc3_.id);
               }
            }
         }
         this._dataProtector.writeNumber(3,param1 == true ? 1 : 0);
      }
      
      public function clientAddBuff(param1:int, param2:int) : void
      {
         var _loc3_:CocoBuffStatList = new CocoBuffStatList();
         var _loc4_:CocoBuffStat = new CocoBuffStat();
         _loc4_.skillId = param1;
         _loc4_.duration = -1;
         _loc4_.type = param2;
         _loc3_.push(_loc4_);
         this.applyBuff(_loc3_);
      }
      
      public function canBuff(param1:AbstractLifeObject) : Boolean
      {
         if(param1 is Character)
         {
            return true;
         }
         return false;
      }
      
      public function setItemCooltime(param1:int, param2:Number, param3:Number = -1) : void
      {
         if(param3 < 0)
         {
            param3 = param2;
         }
         if(Boolean(param2) && param2 > 0)
         {
            this.itemCoolMap[param1] = {
               "remainingTime":param3,
               "totalTime":param2
            };
         }
      }
      
      public function cancelItemCooltime(param1:int, param2:int = 0) : void
      {
         var _loc3_:* = undefined;
         var _loc4_:int = 0;
         var _loc5_:KuaFuManager = KuaFuManager.getInstance();
         for(_loc3_ in this.itemCoolMap)
         {
            _loc4_ = new ConsumeData(int(_loc3_)).coolType;
            if(int(_loc3_) == param1 || param2 != 0 && _loc4_ == param2)
            {
               API.ui.content.menuPane.setCoolDownEffect(KeyDef.KEY_TYPE_CONSUME,int(_loc3_),0,1);
               if(API.ui.content.itemFrame)
               {
                  API.ui.content.itemFrame.setCoolDownEffect(int(_loc3_),0,1);
               }
               if(_loc5_.isInKuaFuBattle)
               {
                  _loc5_.setCoolDownEffect(int(_loc3_),0,1);
               }
               this.itemCoolMap[_loc3_] = null;
               delete this.itemCoolMap[_loc3_];
            }
         }
      }
      
      public function addFlagBuff(param1:int, param2:int, param3:int) : void
      {
         if(param1 != Map.getInstance().data.id)
         {
            return;
         }
         var _loc4_:Object = ImgUtil.getImg(ImgType.Buff,"flag");
         var _loc5_:Object = _loc4_[param2];
         if(!_loc5_)
         {
            return;
         }
         var _loc6_:String = ObjectAccessor.getFromObject(_loc5_,"buffName") || "";
         var _loc7_:String = ObjectAccessor.getFromObject(_loc5_,"buffDesc") || "";
         var _loc8_:MovieClip = PicTool.getJiaHuiPic(param3);
         var _loc9_:Object = {
            "skillId":this.FLAG_BUFF_BASE_ID + param1 + param2,
            "name":_loc6_,
            "remainTime":21000000001,
            "totalTime":21000000001,
            "desc":_loc7_,
            "icon":_loc8_
         };
         UI.getInstance().content.buffPanel.addBuff(_loc9_);
      }
      
      public function playSLJEffect() : void
      {
         this._isSLJPlaying = true;
      }
      
      public function getSkillCooltime(param1:int) : Number
      {
         if(this.skillCoolMap[param1])
         {
            return this.skillCoolMap[param1]["remainingTime"];
         }
         return 0;
      }
      
      public function get fired_not_replay_count() : int
      {
         return this._fired_not_replay_count;
      }
      
      public function set isInvincible(param1:Boolean) : void
      {
         this._dataProtector.writeIndex(1,param1 ? 1 : 0);
      }
      
      public function cancelOhterPlayerBuff(param1:int, param2:Array) : void
      {
         var _loc3_:int = 0;
         var _loc4_:Character = null;
         var _loc5_:Array = null;
         var _loc6_:Pet = null;
         _loc4_ = CharacterHandler.getInstance().getCharacter(param1);
         if(!_loc4_)
         {
            return;
         }
         for each(_loc3_ in param2)
         {
            _loc4_.removeDebuffIcon(_loc3_);
            switch(_loc3_)
            {
               case CocoBuffStatType.DARKSIGHT:
                  _loc4_.isDarkSight = false;
                  _loc5_ = PetHandler.getInstance().getPets(_loc4_.objectId);
                  for each(_loc6_ in _loc5_)
                  {
                     _loc6_.isDarkSight = false;
                  }
                  break;
               case CocoBuffStatType.LOSE_JUMP:
               case CocoBuffStatType.LOSE_EQ_ATK:
               case CocoBuffStatType.LOSE_EQ_DEF:
               case CocoBuffStatType.LOSE_MP:
               case CocoBuffStatType.SEAL:
               case CocoBuffStatType.PET_SEAL:
               case CocoBuffStatType.STUN:
               case CocoBuffStatType.POISON:
               case CocoBuffStatType.REDUCE_ATK:
               case CocoBuffStatType.REDUCE_DEF:
               case CocoBuffStatType.REDUCE_BSK:
               case CocoBuffStatType.REDUCE_AVD:
               case CocoBuffStatType.REDUCE_ATK_SPEED:
               case CocoBuffStatType.ATK_BUFF:
               case CocoBuffStatType.YUE_DU:
                  break;
               case CocoBuffStatType.ADD_ATK:
               case CocoBuffStatType.ADD_DEF:
               case CocoBuffStatType.ADD_BSK:
               case CocoBuffStatType.ADD_AVD:
                  break;
               case CocoBuffStatType.ADD_ATK_SPEED:
                  Darkness.clearupFrom(_loc4_.characterAnimation);
                  break;
               case CocoBuffStatType.CURE_HP_BUFF:
               case CocoBuffStatType.CURE_MP_BUFF:
            }
         }
      }
      
      public function canBeAttack(param1:AbstractLifeObject) : Boolean
      {
         var _loc3_:Boolean = false;
         var _loc2_:Boolean = false;
         if(this.isInvincible)
         {
            return false;
         }
         if(param1 is Monster)
         {
            _loc3_ = true;
            if(API.player.isDarkSight)
            {
               if((param1 as Monster).mobInfo != null && Boolean((param1 as Monster).mobInfo.boss) && (param1 as Monster).mobInfo.level >= API.dataCenter.stats.level)
               {
                  _loc3_ = true;
               }
               else
               {
                  _loc3_ = false;
               }
            }
            _loc2_ = _loc3_ && !API.player.isDead();
         }
         else if(param1 is Character)
         {
            _loc2_ = !API.player.isDarkSight && !API.player.isDead();
            _loc2_ &&= PVPHandler.getInstance().canBePlayerAttack(param1 as Character);
         }
         return _loc2_;
      }
      
      public function isItemCooling(param1:int) : Boolean
      {
         if(Boolean(this.itemCoolMap[param1]) && this.itemCoolMap[param1].remainingTime > 0)
         {
            return true;
         }
         return false;
      }
      
      public function onUpateShuangbeiState(param1:int, param2:int, param3:int, param4:int, param5:int) : void
      {
         var _loc6_:String = null;
         var _loc7_:String = null;
         var _loc8_:Object = null;
         var _loc9_:Object = null;
         if(param4 <= 0)
         {
            UI.getInstance().content.buffPanel.removeBuff(param3);
            delete this.buffs[param3];
         }
         else
         {
            _loc6_ = StringTool.getItemString(param3);
            _loc7_ = StringTool.getItemString(param3,"desc");
            _loc8_ = PicTool.getItemPic(param3);
            _loc9_ = {
               "skillId":param3,
               "name":_loc6_,
               "remainTime":param4,
               "totalTime":param5,
               "desc":_loc7_,
               "icon":_loc8_
            };
            UI.getInstance().content.buffPanel.autoRemove = false;
            UI.getInstance().content.buffPanel.addBuff(_loc9_);
            this.buffs[param3] = 2;
         }
      }
      
      public function addSysBuff(param1:SystemBuffStat) : void
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Buff,"System");
         var _loc3_:Object = _loc2_[param1.type];
         if(!_loc3_)
         {
            return;
         }
         var _loc4_:String = ObjectAccessor.getFromObject(_loc3_,"buffName") || "";
         var _loc5_:String = ObjectAccessor.getFromObject(_loc3_,"buffDesc") || "";
         var _loc6_:* = ObjectAccessor.getFromObject(_loc3_,["icon","value"]);
         var _loc7_:MovieClip = this.getIcon(_loc6_);
         var _loc8_:Object = {
            "skillId":this.SYS_BUFF_BASE_ID + param1.type,
            "name":_loc4_,
            "remainTime":param1.time,
            "totalTime":param1.duration,
            "desc":_loc5_,
            "icon":_loc7_
         };
         UI.getInstance().content.buffPanel.addBuff(_loc8_);
         switch(param1.type)
         {
            case SystemBuffType.MULTI_EXP:
         }
      }
      
      public function applyBuff(param1:CocoBuffStatList) : void
      {
         var _loc3_:CocoBuffStat = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:String = null;
         var _loc7_:Object = null;
         var _loc8_:String = null;
         var _loc9_:Boolean = false;
         var _loc10_:Object = null;
         var _loc11_:Array = null;
         var _loc12_:Number = Number(NaN);
         var _loc13_:Pet = null;
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            _loc3_ = param1[_loc2_];
            _loc4_ = _loc3_.skillId;
            _loc5_ = int(_loc3_.skillLevel || 1);
            _loc9_ = false;
            _loc3_.value *= 100;
            if(_loc4_ < 1000)
            {
               _loc9_ = true;
               _loc8_ = StringTool.getPetSkillString(_loc4_);
               _loc6_ = SkillDataTool.getPetSkillBuffDesc(_loc4_,_loc5_);
               _loc7_ = PicTool.getPetSkillPic(_loc4_);
            }
            else
            {
               _loc8_ = StringTool.getSkillString(_loc4_);
               _loc6_ = SkillDataTool.getSkillBuffDesc(_loc4_,_loc5_);
               _loc7_ = PicTool.getSkillPic(_loc4_);
            }
            _loc10_ = {
               "skillId":_loc4_,
               "name":_loc8_,
               "remainTime":_loc3_.duration / 1000,
               "totalTime":_loc3_.duration / 1000,
               "desc":_loc6_,
               "icon":_loc7_
            };
            if(_loc3_.duration < 0)
            {
               _loc10_.totalTime = _loc10_.remainTime = 2100000001;
            }
            UI.getInstance().content.buffPanel.autoRemove = true;
            UI.getInstance().content.buffPanel.addBuff(_loc10_);
            this.buffs[_loc3_.type] = 1;
            switch(_loc3_.type)
            {
               case CocoBuffStatType.PET_NIUGUIZHIWO:
               case CocoBuffStatType.PET_RONGYANYU:
               case CocoBuffStatType.PET_SHUILONGDUN:
                  this.isInvincible = true;
                  World.getInstance().player.addDebuffIcon(_loc4_,_loc3_.type,_loc9_,_loc3_.duration);
                  TraceUtil.debugTrace("无敌buffStat.type：" + _loc3_.type + "isInvincible ：" + this.isInvincible);
                  break;
               case CocoBuffStatType.TIAN_ZHAO:
                  World.getInstance().player.addDebuffIcon(_loc4_,_loc3_.type,_loc9_,_loc3_.duration);
                  break;
               case CocoBuffStatType.SEAL:
               case CocoBuffStatType.PET_SEAL:
                  World.getInstance().player.addDebuffIcon(_loc4_,_loc3_.type,_loc9_,_loc3_.duration);
                  break;
               case CocoBuffStatType.YUE_DU:
                  InverseColor.applyTo(API.map);
                  API.player.setDirectionConfused(true);
                  this.isYuedu = true;
                  World.getInstance().player.addDebuffIcon(_loc4_,_loc3_.type,_loc9_,_loc3_.duration);
                  break;
               case CocoBuffStatType.INVINCIBLE:
                  this.isInvincible = true;
                  break;
               case CocoBuffStatType.LOSE_EQ_ATK:
                  World.getInstance().player.addDebuffIcon(_loc4_,_loc3_.type,_loc9_,_loc3_.duration);
                  break;
               case CocoBuffStatType.LOSE_EQ_DEF:
                  World.getInstance().player.addDebuffIcon(_loc4_,_loc3_.type,_loc9_,_loc3_.duration);
                  break;
               case CocoBuffStatType.LOSE_MP:
                  World.getInstance().player.addDebuffIcon(_loc4_,_loc3_.type,_loc9_,_loc3_.duration);
                  break;
               case CocoBuffStatType.STUN:
                  API.player.controller.setDirInControl(false,"stun");
                  World.getInstance().player.addDebuffIcon(_loc4_,_loc3_.type,_loc9_,_loc3_.duration);
                  break;
               case CocoBuffStatType.POISON:
                  World.getInstance().player.addDebuffIcon(_loc4_,_loc3_.type,_loc9_,_loc3_.duration);
                  break;
               case CocoBuffStatType.LOSE_JUMP:
                  World.getInstance().player.addDebuffIcon(_loc4_,_loc3_.type,_loc9_,_loc3_.duration);
                  break;
               case CocoBuffStatType.REDUCE_ATK:
                  World.getInstance().player.addDebuffIcon(_loc4_,_loc3_.type,_loc9_,_loc3_.duration);
                  TraceUtil.debugTrace("buff:减攻击");
                  break;
               case CocoBuffStatType.REDUCE_DEF:
                  World.getInstance().player.addDebuffIcon(_loc4_,_loc3_.type,_loc9_,_loc3_.duration);
                  TraceUtil.debugTrace("buff:减防御");
                  break;
               case CocoBuffStatType.REDUCE_BSK:
                  World.getInstance().player.addDebuffIcon(_loc4_,_loc3_.type,_loc9_,_loc3_.duration);
                  TraceUtil.debugTrace("buff:减暴击");
                  break;
               case CocoBuffStatType.REDUCE_AVD:
                  World.getInstance().player.addDebuffIcon(_loc4_,_loc3_.type,_loc9_,_loc3_.duration);
                  TraceUtil.debugTrace("buff:减闪避");
                  break;
               case CocoBuffStatType.CURE_HP_BUFF:
                  TraceUtil.debugTrace("buff:持续回复生命值");
                  break;
               case CocoBuffStatType.CURE_MP_BUFF:
                  TraceUtil.debugTrace("buff:持续回复查克拉");
                  break;
               case CocoBuffStatType.DARKSIGHT:
                  API.player.isDarkSight = true;
                  _loc11_ = PetHandler.getInstance().getPets(DataCenter.getInstance().stats.id);
                  for each(_loc13_ in _loc11_)
                  {
                     _loc13_.isDarkSight = true;
                  }
                  this._buffSlowFactors[CocoBuffStatType.DARKSIGHT] = (100 + _loc3_.value) / 100;
                  _loc12_ = this.getWalkSpeedFactor();
                  World.getInstance().player.walkSpeedFactor = _loc12_;
                  if(API.petHandler.attackPet)
                  {
                     API.petHandler.attackPet.walkSpeedFactor = _loc12_;
                  }
                  if(API.petHandler.myFuShenPet)
                  {
                     API.petHandler.myFuShenPet.walkSpeedFactor = _loc12_;
                  }
                  break;
               case CocoBuffStatType.REDUCE_ATK_SPEED:
                  World.getInstance().player.addDebuffIcon(_loc4_,_loc3_.type,false,_loc3_.duration);
                  this.cooltimeParam = (100 + _loc3_.value) / 100;
                  TraceUtil.debugTrace("buff:持续减攻速");
                  break;
               case CocoBuffStatType.SLOW:
                  World.getInstance().player.addDebuffIcon(_loc4_,_loc3_.type,false,_loc3_.duration);
                  TraceUtil.debugTrace("buff:减速");
                  break;
               case CocoBuffStatType.ATK_BUFF:
               case CocoBuffStatType.FIX_SLOW:
                  World.getInstance().player.addDebuffIcon(_loc4_,_loc3_.type,_loc9_,_loc3_.duration);
                  TraceUtil.debugTrace("buff:持续造成伤害");
                  break;
               case CocoBuffStatType.ADD_ATK_SPEED:
                  Darkness.applyTo(API.player.characterAnimation,0.25);
            }
            _loc2_++;
         }
      }
      
      public function addXueJiBanBuff(param1:int) : void
      {
         UI.getInstance().content.buffPanel.removeBuff(Job0.XueJiBanBuff1);
         UI.getInstance().content.buffPanel.removeBuff(Job0.XueJiBanBuff2);
         if(param1 == AttackColor.NONE)
         {
            return;
         }
         var _loc2_:int = param1 == AttackColor.GREEN ? Job0.XueJiBanBuff2 : Job0.XueJiBanBuff1;
         var _loc3_:String = StringTool.getSkillString(_loc2_);
         var _loc4_:String = StringTool.getSkillString(_loc2_,"desc");
         var _loc5_:Object = PicTool.getSkillPic(_loc2_);
         var _loc6_:int = 2100000001;
         var _loc7_:Object = {
            "skillId":_loc2_,
            "name":_loc3_,
            "remainTime":_loc6_,
            "totalTime":_loc6_,
            "desc":_loc4_,
            "icon":_loc5_
         };
         UI.getInstance().content.buffPanel.addBuff(_loc7_);
      }
      
      public function switchTarget() : void
      {
         var _loc1_:Array = null;
         var _loc2_:Array = null;
         var _loc3_:AbstractLifeObject = null;
         var _loc5_:int = 0;
         var _loc6_:Flag = null;
         var _loc4_:AbstractLifeObject = TargetHandler.getInstance().viewTarget;
         switch(PVPHandler.getInstance().pvpMode)
         {
            case PVPHandler.NONE:
               _loc1_ = CommonAttack.toArray(MonsterHandler.getInstance().monsters);
               _loc3_ = CommonAttack.getNearestLifeObj(_loc1_);
               if(!_loc3_ || _loc4_ == _loc3_)
               {
                  _loc3_ = CommonAttack.getNearestLifeObj(_loc1_);
               }
               break;
            case PVPHandler.PVP_TEAM:
               _loc1_ = CommonAttack.toArray(MonsterHandler.getInstance().monsters);
               _loc2_ = CommonAttack.toArray(CharacterHandler.getInstance().characters);
               _loc2_ = _loc2_.concat(_loc1_);
               _loc5_ = 0;
               while(++_loc5_ < 10)
               {
                  _loc3_ = CommonAttack.getNearestLifeObj(_loc2_);
                  if(Boolean(_loc3_) && _loc3_ != _loc4_ && (_loc3_ is Monster || _loc3_ is Character && !DataCenter.getInstance().isInTroop(_loc3_.objectId)))
                  {
                     break;
                  }
                  _loc3_ = null;
               }
               break;
            case PVPHandler.PVP_FAMILY:
               _loc1_ = CommonAttack.toArray(MonsterHandler.getInstance().monsters);
               _loc2_ = CommonAttack.toArray(CharacterHandler.getInstance().characters);
               _loc2_ = _loc2_.concat(_loc1_);
               _loc6_ = FlagHandler.getInstance().getCrtFlag();
               if(_loc6_ != null)
               {
                  _loc2_.push(_loc6_);
               }
               _loc5_ = 0;
               while(++_loc5_ < 10)
               {
                  _loc3_ = CommonAttack.getNearestLifeObj(_loc2_);
                  if(Boolean(_loc3_) && _loc3_ != _loc4_ && (_loc3_ is Monster || _loc3_ is Flag || _loc3_ is Character && (_loc3_ as Character).charinfo && DataCenter.getInstance().guildId != (_loc3_ as Character).charinfo.guildId))
                  {
                     break;
                  }
                  _loc3_ = null;
               }
               break;
            case PVPHandler.PVP_NONE:
            case PVPHandler.PVP_ZHENYING:
               _loc1_ = CommonAttack.toArray(MonsterHandler.getInstance().monsters);
               _loc2_ = CommonAttack.toArray(CharacterHandler.getInstance().characters);
               _loc2_ = _loc2_.concat(_loc1_);
               _loc3_ = CommonAttack.getNearestLifeObj(_loc2_);
               if(!_loc3_ || _loc4_ == _loc3_)
               {
                  _loc3_ = CommonAttack.getNearestLifeObj(_loc2_);
               }
         }
         if(_loc3_)
         {
            if(MuYeDaZhanManager.getInstance().isInMuYeDaZhan)
            {
               if(MuYeDaZhanManager.getInstance().getSelfZhenYing() == MuYeDaZhanManager.getInstance().getPlayerZhenYing(_loc3_.objectId))
               {
                  return;
               }
            }
            TargetHandler.getInstance().viewTarget = _loc3_;
         }
      }
      
      public function get autoUpgradeSkill() : Boolean
      {
         var _loc1_:Number = this._dataProtector.readNumber(3);
         return _loc1_ == 1 ? true : false;
      }
      
      public function fireSkillKeyDown(param1:int) : void
      {
         if(!API.gameKey.uiKeyEnable)
         {
            return;
         }
         var _loc2_:Object = {};
         if(Job0.isSkillForbiden(param1))
         {
            return;
         }
         if(AbstractAttackSkill.canUseSkill(param1,_loc2_))
         {
            SkillExecute.getInstance().checkAndFire(param1);
         }
         else
         {
            switch(_loc2_.type)
            {
               case "level":
                  UI.getInstance().addNotice(LangUtilCore.get("WARNING_SKILL_LEVEL") + " [id=" + param1 + " lv=" + API.dataCenter.getSkillLevel(param1) + " base=" + API.dataCenter.getSkillInfo(param1).skillLevel + " mp=" + API.dataCenter.stats.mp + " n=" + API.dataCenter.skillInfoList.length + "]");
                  break;
               case "zq":
                  UI.getInstance().addNotice(LangUtilCore.get("WARNING_SKILL_ZQ"));
                  break;
               case "mp":
                  UI.getInstance().addNotice(LangUtilCore.get("WARNING_SKILL_MP") + " [id=" + param1 + " lv=" + API.dataCenter.getSkillLevel(param1) + " mp=" + API.dataCenter.stats.mp + " cost=" + SkillDataTool.getSkillMp(param1,API.dataCenter.getSkillLevel(param1)) + "]");
            }
            SkillExecute.getInstance().checkAndFire(0);
         }
      }
      
      public function isCooling(param1:int) : Boolean
      {
         if(Boolean(this.skillCoolMap[param1]) && this.skillCoolMap[param1].remainingTime > 0)
         {
            return true;
         }
         Util.CE_Mark();
         return false;
      }
      
      public function get isInvincible() : Boolean
      {
         return this._dataProtector.readIndex(1) == 1;
      }
      
      public function cancelBuff(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         var _loc4_:Number = Number(NaN);
         var _loc5_:Pet = null;
         for each(_loc2_ in param1)
         {
            delete this.buffs[_loc2_];
            World.getInstance().player.removeDebuffIcon(_loc2_);
            switch(_loc2_)
            {
               case CocoBuffStatType.PET_NIUGUIZHIWO:
                  this.isInvincible = false;
                  UI.getInstance().content.buffPanel.removeBuff(PetSkillConst.NiuGuiZhiWo);
                  TraceUtil.debugTrace("取消无敌type：" + _loc2_ + "isInvincible ：" + this.isInvincible);
                  break;
               case CocoBuffStatType.PET_RONGYANYU:
                  this.isInvincible = false;
                  UI.getInstance().content.buffPanel.removeBuff(PetSkillConst.RongYanYu);
                  TraceUtil.debugTrace("取消无敌type：" + _loc2_ + "isInvincible ：" + this.isInvincible);
                  break;
               case CocoBuffStatType.PET_SHUILONGDUN:
                  this.isInvincible = false;
                  UI.getInstance().content.buffPanel.removeBuff(PetSkillConst.ShuiLongDun);
                  TraceUtil.debugTrace("取消无敌type：" + _loc2_ + "isInvincible ：" + this.isInvincible);
                  break;
               case CocoBuffStatType.REDUCE_AVD_ADD_MAXHP:
                  UI.getInstance().content.buffPanel.removeBuff(Job0.LunHuiYan1);
                  break;
               case CocoBuffStatType.REDUCE_DEF_ADD_ATK:
                  UI.getInstance().content.buffPanel.removeBuff(Job0.LunHuiYan2);
                  break;
               case CocoBuffStatType.TIAN_ZHAO:
                  UI.getInstance().content.buffPanel.removeBuff(Job0.JINSHU_TIAN_ZHAO);
                  break;
               case CocoBuffStatType.SEAL:
               case CocoBuffStatType.PET_SEAL:
                  break;
               case CocoBuffStatType.COUPLE_MOB_EXP:
                  UI.getInstance().content.buffPanel.removeBuff(Job0.couple3);
                  break;
               case CocoBuffStatType.COUPLE_HEAL_RATE:
                  UI.getInstance().content.buffPanel.removeBuff(Job0.couple4);
                  break;
               case CocoBuffStatType.COUPLE_PROTECT:
                  UI.getInstance().content.buffPanel.removeBuff(Job0.couple5);
                  break;
               case CocoBuffStatType.YUE_DU:
                  this.isYuedu = false;
                  API.player.setDirectionConfused(false);
                  InverseColor.clearupFrom(API.map);
                  break;
               case CocoBuffStatType.INVINCIBLE:
                  this.isInvincible = false;
                  UI.getInstance().content.buffPanel.removeBuff(Job0.buff_invincible);
                  break;
               case CocoBuffStatType.LOSE_EQ_ATK:
                  UI.getInstance().content.buffPanel.removeBuff(Job0.Debuff3);
                  break;
               case CocoBuffStatType.LOSE_EQ_DEF:
                  UI.getInstance().content.buffPanel.removeBuff(Job0.Debuff4);
                  break;
               case CocoBuffStatType.LOSE_MP:
                  UI.getInstance().content.buffPanel.removeBuff(Job0.Debuff2);
                  break;
               case CocoBuffStatType.STUN:
                  API.player.controller.setDirInControl(true,"stun");
                  UI.getInstance().content.buffPanel.removeBuff(Job0.ProbAttack2);
                  break;
               case CocoBuffStatType.POISON:
                  UI.getInstance().content.buffPanel.removeBuff(Job0.ProbAttack3);
                  break;
               case CocoBuffStatType.LOSE_JUMP:
                  GuajiHandler.getInstance().clearTempWrong();
                  UI.getInstance().content.buffPanel.removeBuff(Job0.Debuff5);
                  break;
               case CocoBuffStatType.ADD_ATK:
                  UI.getInstance().content.buffPanel.removeBuff(Job0.AddAttack);
                  break;
               case CocoBuffStatType.ADD_DEF:
                  UI.getInstance().content.buffPanel.removeBuff(Job0.AddDefence);
                  break;
               case CocoBuffStatType.ADD_AVD:
                  UI.getInstance().content.buffPanel.removeBuff(Job0.JINSHU_ADD_AVD);
                  break;
               case CocoBuffStatType.ADD_BSK:
                  UI.getInstance().content.buffPanel.removeBuff(Job0.JINSHU_ADD_BSK);
                  break;
               case CocoBuffStatType.ADD_ATK_SPEED:
                  Darkness.clearupFrom(API.player.characterAnimation);
                  UI.getInstance().content.buffPanel.removeBuff(Job0.JINSHU_ADD_ATK_SPEED);
                  break;
               case CocoBuffStatType.REDUCE_ATK:
                  TraceUtil.debugTrace("取消buff:减攻击");
                  break;
               case CocoBuffStatType.REDUCE_DEF:
                  TraceUtil.debugTrace("取消buff:减防御");
                  break;
               case CocoBuffStatType.REDUCE_BSK:
                  TraceUtil.debugTrace("取消buff:减暴击");
                  break;
               case CocoBuffStatType.REDUCE_AVD:
                  TraceUtil.debugTrace("取消buff:减闪避");
                  break;
               case CocoBuffStatType.CURE_HP_BUFF:
                  TraceUtil.debugTrace("取消buff:持续回复生命值");
                  break;
               case CocoBuffStatType.CURE_MP_BUFF:
                  TraceUtil.debugTrace("取消buff:持续回复查克拉");
                  break;
               case CocoBuffStatType.DARKSIGHT:
                  API.player.isDarkSight = false;
                  _loc3_ = PetHandler.getInstance().getPets(DataCenter.getInstance().stats.id);
                  for each(_loc5_ in _loc3_)
                  {
                     _loc5_.isDarkSight = false;
                  }
                  UI.getInstance().content.buffPanel.removeBuff(Job0.darkSight);
                  delete this._buffSlowFactors[CocoBuffStatType.DARKSIGHT];
                  _loc4_ = this.getWalkSpeedFactor();
                  World.getInstance().player.walkSpeedFactor = _loc4_;
                  if(API.petHandler.attackPet)
                  {
                     API.petHandler.attackPet.walkSpeedFactor = _loc4_;
                  }
                  if(API.petHandler.myFuShenPet)
                  {
                     API.petHandler.myFuShenPet.walkSpeedFactor = _loc4_;
                  }
                  break;
               case CocoBuffStatType.REDUCE_ATK_SPEED:
                  TraceUtil.debugTrace("取消buff:减攻速");
                  this.cooltimeParam = 1;
                  break;
               case CocoBuffStatType.SLOW:
                  TraceUtil.debugTrace("取消buff:减速");
                  break;
               case CocoBuffStatType.ATK_BUFF:
                  TraceUtil.debugTrace("取消buff:持续对敌人造成伤害");
                  break;
               case CocoBuffStatType.PET_ADD_ATK:
                  UI.getInstance().content.buffPanel.removeBuff(PetSkillConst.AddAtk);
                  break;
               case CocoBuffStatType.PET_ADD_DEF:
                  UI.getInstance().content.buffPanel.removeBuff(PetSkillConst.AddDef);
                  break;
               case CocoBuffStatType.PET_ADD_AVD:
                  UI.getInstance().content.buffPanel.removeBuff(PetSkillConst.AddAvd);
                  break;
               case CocoBuffStatType.PET_ADD_BSK:
                  UI.getInstance().content.buffPanel.removeBuff(PetSkillConst.AddBsk);
            }
         }
      }
      
      public function petFire(param1:int) : void
      {
         SkillFactory.getInstance().getPetSkill(param1).fire();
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
      
      public function addNetbarBuff() : void
      {
         var _loc1_:int = 9000201;
         var _loc2_:String = StringTool.getSkillString(_loc1_);
         var _loc3_:String = SkillDataTool.getSkillBuffDesc(_loc1_,1);
         var _loc4_:Object = PicTool.getSkillPic(_loc1_);
         var _loc5_:int = 2100000001;
         var _loc6_:Object = {
            "skillId":_loc1_,
            "name":_loc2_,
            "remainTime":_loc5_,
            "totalTime":_loc5_,
            "desc":_loc3_,
            "icon":_loc4_
         };
         UI.getInstance().content.buffPanel.addBuff(_loc6_);
      }
      
      public function getSLJEffect() : FrameQueueAnimation
      {
         var _loc1_:Object = null;
         if(this._sljEffect == null)
         {
            _loc1_ = SkillDataTool.getBallObejct(Job0.SLJ_EFFECT,1);
            this._sljEffect = new FrameQueueAnimation(true);
            this._sljEffect.data = _loc1_;
         }
         return this._sljEffect;
      }
      
      public function hasBuffOfSkill(param1:int) : Boolean
      {
         var _loc2_:int = SkillDataTool.getSkillBuffType(param1);
         return this.buffs[_loc2_] == 1;
      }
   }
}

