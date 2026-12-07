package com.mxw.roles
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.language.CNCore;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.gameCommon.managers.DatManager;
   import com.mxw.common.gameCommon.managers.DatManagerEvent;
   import com.mxw.common.gameCommon.utils.DisplayUtil;
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.sound.SoundConstants;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.CommonHpBar;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.common.ui.chat.ChatBalloon;
   import com.mxw.data.AttackColor;
   import com.mxw.data.MobJingYingInfo;
   import com.mxw.data.MonsterSpawnInfo;
   import com.mxw.data.buff.CocoBuffStat;
   import com.mxw.data.buff.CocoBuffStatList;
   import com.mxw.data.enums.CocoBuffStatType;
   import com.mxw.data.enums.CocoStatType;
   import com.mxw.data.enums.PetAptitude;
   import com.mxw.data.utils.DataProtector;
   import com.mxw.map.data.Foothold;
   import com.mxw.roles.ai.MonsterParameter;
   import com.mxw.roles.ai.MonsterPathHandler;
   import com.mxw.roles.aura.AuraLayerItem;
   import com.mxw.roles.avatar.MonsterSprite;
   import com.mxw.roles.avatar.RoleNamePane;
   import com.mxw.roles.controllers.MobCommandController;
   import com.mxw.roles.controllers.mob.MobControllerFactory;
   import com.mxw.roles.data.MobInfo;
   import com.mxw.roles.enums.MobAction;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.roles.samplers.Sampler;
   import com.mxw.uifl.utils.TraceUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.utils.Dictionary;
   import flash.utils.Timer;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   import gs.TweenLite;
   
   public class Monster extends AbstractLifeObject
   {
      
      public static const COMBO_TIME:int = 1000;
      
      public static const TIME_ATTRI_CHANGE_TIP:int = 200;
      
      private static const MAX_ATTRI_CHANGE_TIPS_PER_FRAME:int = 6;
      
      private static var _attriChangeTipsThisFrame:int = 0;
      
      protected var _hasRegenAction:Boolean;
      
      public var buff_reduceBsk:int = 0;
      
      public var isHit:Boolean = false;
      
      public var curSkill:Object;
      
      protected var buffEffectDic:Dictionary = new Dictionary();
      
      protected var _petAptitude:int;
      
      private var _mobHpBar:CommonHpBar = null;
      
      public var percentHp:int = 100;
      
      public var clientCombatHp:Number = -1;
      
      protected var _hasJumpAction:Boolean;
      
      protected var _outerBodyRect:Rectangle = new Rectangle();
      
      public var AIStop:Boolean = false;
      
      protected var _hasMove:Boolean;
      
      protected var _petlink:int;
      
      protected var _isPetMonster:Boolean = false;
      
      public var buff_reduceAtk:int = 0;
      
      private var fixSlowFactor_:Number = 0;
      
      public var usingSkillList:Object = new Object();
      
      protected var _monsterSpawnInfo:MonsterSpawnInfo;
      
      private var _isInvincibilty:Boolean = false;
      
      public var forcedSkills:Array;
      
      public var fixToFloor:Boolean = true;
      
      public var bianyiOrBossEffect:AuraLayerItem;
      
      protected var _hasMissAction:Boolean;
      
      private var _rangeShade:Sprite;
      
      public var jingyings:Array = [];
      
      protected var _mobInfo:MobInfo;
      
      protected var speakTimer:Timer;
      
      public var buff_reduceAvd:int = 0;
      
      protected var speakPane:ChatBalloon;
      
      private var _crtHideHpBarTimeout:int = -1;
      
      protected var timeLeftAttriChangeTip:int = 0;
      
      protected var _petOwnerId:int;
      
      protected var nowComboAction:Array;
      
      public var lastFightPoint:Point;
      
      protected var _sampler:Sampler = null;
      
      protected var _aryAttriChangeTips:Array;
      
      protected var _hasStandAction:Boolean;
      
      protected var _hasSkillActions:Boolean;
      
      protected var _hasChaseAction:Boolean;
      
      protected var _hasFlyAction:Boolean;
      
      public var isDebug_m:Boolean = false;
      
      public var attackCDList:Object = new Object();
      
      public var buff_loseMp:int = 0;
      
      protected var buffEffectContainer:Sprite;
      
      public var buff_stun:int = 0;
      
      protected var _hasDieAction:Boolean;
      
      private var _objIdText:TextField;
      
      protected var _mobId:int;
      
      public var aiState:int = -1;
      
      protected var _skillActions:Array;
      
      public var buff_loseJump:Boolean = false;
      
      public var dieAnimationEnd:Boolean = false;
      
      protected var nowComboIndex:int;
      
      public var pathHandler:MonsterPathHandler;
      
      protected var _hasAttackActions:Boolean;
      
      public var aiText:TextField;
      
      public var buff_reduceAtkSpeed:int = 0;
      
      private var _attackMobs:Array;
      
      protected var _mobData:Object;
      
      protected var _attackActions:Array;
      
      public var buffTypeApplyed:Array = [];
      
      public var isUsedBySkillEffect:Boolean = false;
      
      private var slowFactor_:Number = 0;
      
      public var buff_reduceDef:int = 0;
      
      public var allSkillCDList:Object = new Object();
      
      protected var _regenActions:Array;
      
      private var _birthPt:Point = new Point();
      
      public var tickDelay:int;
      
      private var _ownProtector:DataProtector = new DataProtector(4,[0,0,0,0]);
      
      protected var nowComboLeftTime:int;
      
      protected var _mobNamePane:RoleNamePane = null;
      
      private var realSpeedFactor:Number = 0;
      
      protected var _dieActions:Array;
      
      protected var pastTime:int;
      
      public function Monster(param1:MonsterSpawnInfo)
      {
         if(param1)
         {
            this._monsterSpawnInfo = param1;
            objectId = param1.objectId;
            this._mobId = param1.id;
            this.forcedSkills = param1.forcedSkills;
            this.jingyings = param1.jingYings;
            super();
            this.initializeLook(this.mobId);
            this.addbuffcontainer();
         }
      }
      
      public static function beginAttriChangeTipFrame() : void
      {
         _attriChangeTipsThisFrame = 0;
      }
      
      private static function tryConsumeAttriChangeTipBudget() : Boolean
      {
         if(_attriChangeTipsThisFrame >= MAX_ATTRI_CHANGE_TIPS_PER_FRAME)
         {
            return false;
         }
         var _loc2_:int = int(_attriChangeTipsThisFrame + 1);
         _attriChangeTipsThisFrame = _loc2_;
         return true;
      }
      
      public function get regenActions() : Array
      {
         return this._regenActions;
      }
      
      public function speakWords(param1:String, param2:int = 3000) : void
      {
         if(!param1)
         {
            return;
         }
         if(!this.speakPane)
         {
            this.speakPane = new ChatBalloon();
            this.speakPane.skin = ChatBalloon.CHAR_0;
         }
         if(API.overheadLayer)
         {
            API.overheadLayer.addChild(this.speakPane);
         }
         this.speakPane.x = x;
         this.speakPane.y = y - this.mobBmdHeight - 2;
         this.speakPane.text = param1;
         if(this.speakTimer)
         {
            this.speakTimer.stop();
            this.speakTimer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.removeSpeakPane);
            this.speakTimer = null;
         }
         this.speakTimer = new Timer(param2,1);
         this.speakTimer.addEventListener(TimerEvent.TIMER_COMPLETE,this.removeSpeakPane);
         this.speakTimer.start();
      }
      
      public function get birthPoint() : Point
      {
         return this._birthPt;
      }
      
      public function get sampler() : Sampler
      {
         return this._sampler;
      }
      
      public function get isAttack() : Boolean
      {
         return this._ownProtector.readIndex(2) == 1;
      }
      
      public function set sampler(param1:Sampler) : void
      {
         this._sampler = param1;
         if(this._sampler)
         {
            this._sampler.character = this;
         }
      }
      
      public function cancelMonsterStatus(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = int(param1.length);
         while(_loc2_ < _loc3_)
         {
            this.removeBuffEffect(param1[_loc2_]);
            removeDebuffIcon(param1[_loc2_]);
            switch(param1[_loc2_])
            {
               case CocoBuffStatType.ADD_ATK:
                  break;
               case CocoBuffStatType.DAMAGE_REDUCE:
                  break;
               case CocoBuffStatType.DAMAGE_REFLECT:
               case CocoBuffStatType.PET_SHUILONGDUN:
                  break;
               case CocoBuffStatType.LOSE_JUMP:
               case CocoBuffStatType.PET_LOSE_JUMP:
                  this.buff_loseJump = false;
                  break;
               case CocoBuffStatType.LOSE_EQ_ATK:
                  break;
               case CocoBuffStatType.LOSE_EQ_DEF:
                  break;
               case CocoBuffStatType.LOSE_MP:
               case CocoBuffStatType.TIAN_ZHAO:
               case CocoBuffStatType.PET_LOSE_MP:
                  this.buff_loseMp = 0;
                  break;
               case CocoBuffStatType.REDUCE_ATK:
               case CocoBuffStatType.PET_REDUCE_ATK:
                  this.buff_reduceAtk = 0;
                  TraceUtil.debugTrace("buff:减攻击");
                  break;
               case CocoBuffStatType.REDUCE_DEF:
               case CocoBuffStatType.PET_REDUCE_DEF:
                  this.buff_reduceDef = 0;
                  TraceUtil.debugTrace("buff:减防御");
                  break;
               case CocoBuffStatType.REDUCE_BSK:
               case CocoBuffStatType.PET_REDUCE_BSK:
                  this.buff_reduceBsk = 0;
                  TraceUtil.debugTrace("buff:减暴击");
                  break;
               case CocoBuffStatType.REDUCE_AVD:
               case CocoBuffStatType.PET_REDUCE_AVD:
                  this.buff_reduceAvd = 0;
                  TraceUtil.debugTrace("buff:减闪避");
                  break;
               case CocoBuffStatType.REDUCE_ATK_SPEED:
               case CocoBuffStatType.PET_REDUCE_ATK_SPEED:
                  this.buff_reduceAtkSpeed = 0;
                  TraceUtil.debugTrace("buff:减攻速");
                  break;
               case CocoBuffStatType.SLOW:
               case CocoBuffStatType.PET_SLOW:
                  this.slowFactor_ = 0;
                  walkSpeedFactor = this.fixSlowFactor_ == 0 ? this.realSpeedFactor : this.fixSlowFactor_;
                  break;
               case CocoBuffStatType.FIX_SLOW:
                  this.fixSlowFactor_ = 0;
                  walkSpeedFactor = this.slowFactor_ == 0 ? this.realSpeedFactor : this.slowFactor_;
                  break;
               case CocoBuffStatType.STUN:
               case CocoBuffStatType.PET_STUN:
               case CocoBuffStatType.PET_NIUGUIZHIWO:
                  this.buff_stun = 0;
                  break;
               case CocoBuffStatType.ATK_BUFF:
                  TraceUtil.debugTrace("buff:持续造成伤害");
            }
            _loc2_++;
         }
      }
      
      public function set birthPoint(param1:Point) : void
      {
         this._birthPt.x = param1.x;
         this._birthPt.y = param1.y;
      }
      
      public function set isAttack(param1:Boolean) : void
      {
         this._ownProtector.writeIndex(2,param1 ? 1 : 0);
      }
      
      override public function checkMemory() : Boolean
      {
         return _dataProtector.checkMemory() && this._ownProtector.checkMemory();
      }
      
      public function player_addAttriChangeTip(param1:String, param2:int, param3:Boolean, param4:int = 0, param5:uint = 16776960) : void
      {
         switch(param4)
         {
            case CocoStatType.ZQ:
               param5 = 39423;
               break;
            case CocoStatType.HP:
            case CocoStatType.MAXHP:
               param5 = 16737792;
               break;
            case CocoStatType.MP:
            case CocoStatType.MAXMP:
               param5 = 6737151;
               break;
            case CocoStatType.CHAR_HP_COMMON:
            case CocoStatType.CHAR_HP_BSK:
            case CocoStatType.MOB_HP_BSK:
               param5 = 16711680;
               break;
            case CocoStatType.MOB_HP_COMMON:
               param5 = 16777215;
               break;
            case CocoStatType.SKILL:
               param5 = 3316223;
               break;
            default:
               param5 = 16776960;
         }
         if(param2 == 0 && param1 == "")
         {
            param5 = 255;
         }
         if(this._aryAttriChangeTips == null)
         {
            this._aryAttriChangeTips = new Array();
         }
         this._aryAttriChangeTips.push({
            "tip":param1,
            "num":param2,
            "add":param3,
            "color":param5
         });
         while(this._aryAttriChangeTips.length > 50)
         {
            this._aryAttriChangeTips.shift();
         }
      }
      
      public function get mobId() : int
      {
         return this._mobId;
      }
      
      private function hideMobHpBar() : void
      {
         if(Boolean(this._mobHpBar) && contains(this._mobHpBar))
         {
            removeChild(this._mobHpBar);
            this._mobHpBar = null;
         }
      }
      
      protected function removeSpeakPane(param1:* = null) : void
      {
         if(this.speakPane != null && Boolean(API.overheadLayer) && API.overheadLayer.getChildIndex(this.speakPane) > -1)
         {
            API.overheadLayer.removeChild(this.speakPane);
            this.speakPane = null;
         }
      }
      
      public function get hasJumpAction() : Boolean
      {
         return this._hasJumpAction;
      }
      
      override public function get outerBodyRect() : Rectangle
      {
         if(this.bodyRect == null)
         {
            this._outerBodyRect = null;
         }
         else
         {
            GeomUtil.copyRectangle(this._outerBodyRect,this.bodyRect);
            this._outerBodyRect.offset(x,y);
         }
         return this._outerBodyRect;
      }
      
      protected function tickAttack() : void
      {
         if(this.isDoingAttackAction() && hasReachedAnimationEnd())
         {
            this.setAction(MobAction.stand);
            this.isAttack = false;
            this.setVelocity({"x":0});
         }
         else if(!this.isDoingAttackAction() && this.isAttack)
         {
            this.isAttack = false;
         }
      }
      
      public function removeAttackMonster(param1:int) : void
      {
         var _loc2_:int = 0;
         if(this._attackMobs)
         {
            _loc2_ = this._attackMobs.indexOf(param1);
            if(_loc2_ != -1)
            {
               this._attackMobs.splice(_loc2_,1);
            }
         }
      }
      
      override protected function needCheckFoodhold(param1:Foothold) : Boolean
      {
         return true;
      }
      
      protected function initializeLook(param1:int) : void
      {
         this._mobId = param1;
         this.monsterAnimation.skin = param1;
         this._mobData = PicTool.getMonsterObject(param1);
         if(this._mobData == null)
         {
            DatManager.getInstance().addEventListener(DatManagerEvent.DATCOMPLETE,this._onLoadMobData);
         }
         else
         {
            this._onLoadMobData();
         }
      }
      
      public function get isInvincibilty() : Boolean
      {
         return this._isInvincibilty;
      }
      
      public function get dieActions() : Array
      {
         return this._dieActions;
      }
      
      private function layerAura() : void
      {
         if(currFoothold)
         {
            ALayerManager.getInstance().getALayer(currFoothold.index1).addChild(this.bianyiOrBossEffect);
         }
         else if(oldFoothold == null && _foothodY == int.MIN_VALUE)
         {
            ALayerManager.getInstance().getALayer(7).addChild(this.bianyiOrBossEffect);
         }
      }
      
      override public function tickAnimation(param1:int) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:FrameQueueAnimation = null;
         var _loc4_:Boolean = false;
         if(pause)
         {
            return;
         }
         super.tickAnimation(param1);
         tickStance(param1);
         this.tickHitAndDie(param1);
         for(_loc2_ in this.buffEffectDic)
         {
            _loc3_ = this.buffEffectDic[_loc2_] as FrameQueueAnimation;
            _loc3_.tick(param1);
            _loc4_ = false;
            if(ObjectAccessor.getFromObject(_loc3_.data,"repeat") != 1 && _loc3_.actionEnd())
            {
               _loc4_ = true;
            }
            if(_loc4_)
            {
               this.removeBuffEffect(_loc2_);
            }
         }
         this.tickAttack();
      }
      
      override protected function applyVelocity(param1:int) : void
      {
         super.applyVelocity(param1);
      }
      
      public function get inControl() : Boolean
      {
         return this._ownProtector.readIndex(1) == 1;
      }
      
      public function removeAll() : void
      {
         this.removeSpeakPane();
         this.destoryAura();
      }
      
      public function die() : void
      {
         isDie = true;
         this.setVelocity({
            "x":0,
            "y":0
         });
         if(Boolean(API.targetHandler.curTarget) && API.targetHandler.curTarget.objectId == objectId)
         {
            API.targetHandler.curTarget = null;
         }
         if(this._monsterSpawnInfo.type == MonsterSpawnInfo.FAKE)
         {
            API.soundPlayer.play(SoundConstants.SOUND_POUF);
         }
      }
      
      private function onFinishTipUpTween(param1:Sprite) : void
      {
         TweenLite.to(param1,TIME_ATTRI_CHANGE_TIP * 3 / 1000,{
            "y":-this.mobBmdHeight - 30 + 12,
            "alpha":0.2,
            "onComplete":this.onFinishTipDownTween,
            "onCompleteParams":[param1]
         });
      }
      
      public function get isPetMonster() : Boolean
      {
         return this._isPetMonster;
      }
      
      public function set isSkill(param1:Boolean) : void
      {
         this._ownProtector.writeIndex(3,param1 ? 1 : 0);
      }
      
      public function addJingyingIcons() : void
      {
         var _loc4_:MobJingYingInfo = null;
         var _loc5_:MovieClip = null;
         if(!this.jingyings)
         {
            return;
         }
         var _loc1_:int = 30;
         var _loc2_:Sprite = new Sprite();
         var _loc3_:int = 0;
         while(_loc3_ < this.jingyings.length)
         {
            _loc4_ = this.jingyings[_loc3_];
            _loc5_ = PicTool.getEliteMobIcon(_loc4_.attrType);
            _loc2_.addChild(_loc5_);
            _loc5_.x = _loc3_ * (_loc1_ + 2);
            _loc3_++;
         }
         addChild(_loc2_);
         _loc2_.y = 40;
         _loc2_.x = -_loc1_ / 2 * _loc3_ + _loc1_ / 2;
      }
      
      public function get hasMissAction() : Boolean
      {
         return this._hasMissAction;
      }
      
      public function destoryAura() : void
      {
         if(Boolean(this.bianyiOrBossEffect) && this.bianyiOrBossEffect.inLayerNow)
         {
            ALayerManager.getInstance().removeChild(this.bianyiOrBossEffect);
         }
         this.bianyiOrBossEffect = null;
      }
      
      protected function addbuffcontainer() : void
      {
         var _loc1_:Sprite = null;
         this.buffEffectContainer = new Sprite();
         addChild(this.buffEffectContainer);
         if(this.isDebug_m)
         {
            _loc1_ = new Sprite();
            _loc1_.graphics.beginFill(0);
            _loc1_.graphics.drawCircle(0,-50,10);
            _loc1_.graphics.endFill();
            addChild(_loc1_);
         }
      }
      
      override protected function onMouseSelect(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         if(!this._isPetMonster)
         {
            if(API.player.movementAction != MovementAction.SIT1 && Boolean(API.skillHandler.canAttack(this)))
            {
               if(API.targetHandler.curTarget != this)
               {
                  API.player.stopPathFind();
               }
               API.targetHandler.setCurTarget(this,true);
            }
         }
         else
         {
            _loc2_ = this.getCanPetMonsterCapture();
            if(_loc2_ == 0)
            {
               API.targetHandler.gotoCapturePet(this);
            }
            else if(_loc2_ == 1)
            {
               API.ui.addNotice(CNCore.PET_NO_CAPTURE_LEVEL);
            }
            else if(_loc2_ == 2)
            {
               API.ui.addNotice(CNCore.PET_NO_CAPTURE_OTHERS);
            }
         }
         API.targetHandler.viewTarget = this;
      }
      
      public function get bodyRect() : Rectangle
      {
         return (animation as MonsterSprite).bodyRect;
      }
      
      public function set isInvincibilty(param1:Boolean) : void
      {
         this._isInvincibilty = param1;
      }
      
      public function get hasStandAction() : Boolean
      {
         return this._hasStandAction;
      }
      
      private function onFinishTipLeftTween(param1:Sprite) : void
      {
         TweenLite.to(param1,TIME_ATTRI_CHANGE_TIP * 3 / 1000,{
            "x":30,
            "alpha":0.2,
            "onComplete":this.onFinishTipDownTween,
            "onCompleteParams":[param1]
         });
      }
      
      override protected function tikcLayer(param1:int) : void
      {
         if(this.bianyiOrBossEffect)
         {
            this.layerAura();
         }
         super.tikcLayer(param1);
      }
      
      public function get monsterAnimation() : MonsterSprite
      {
         return animation as MonsterSprite;
      }
      
      public function get attacMobs() : Array
      {
         return this._attackMobs;
      }
      
      public function get spawnInfo() : MonsterSpawnInfo
      {
         return this._monsterSpawnInfo;
      }
      
      public function get mobData() : Object
      {
         return this._mobData;
      }
      
      public function get mobBmdHeight() : Number
      {
         var _loc1_:MonsterSprite = this.monsterAnimation as MonsterSprite;
         if(_loc1_)
         {
            return _loc1_.mobBmdHeight;
         }
         return 0;
      }
      
      public function get hasChaseAction() : Boolean
      {
         return this._hasChaseAction;
      }
      
      override public function showViewTargetEffect(param1:Boolean) : void
      {
         if(param1 != _nowshowTargetEffect)
         {
            _nowshowTargetEffect = param1;
            if(!_nowshowTargetEffect)
            {
               removeChild(MobMouseOverEffectSkin);
            }
            else
            {
               MobMouseOverEffectSkin.x = 0;
               MobMouseOverEffectSkin.y = -this.mobBmdHeight - 8;
               addChild(MobMouseOverEffectSkin);
            }
            _nowshowTargetEffect = param1;
         }
      }
      
      public function showHp(param1:int) : void
      {
         this.percentHp = param1;
         if(this.mobInfo)
         {
            if(this.clientCombatHp < 0 || Math.round(this.clientCombatHp * 100 / this.clientCombatMaxHp) != param1)
            {
               this.clientCombatHp = Math.max(0,Math.round(this.clientCombatMaxHp * param1 / 100));
            }
         }
         if(this._crtHideHpBarTimeout != -1)
         {
            clearTimeout(this._crtHideHpBarTimeout);
            this._crtHideHpBarTimeout = -1;
         }
         if(null == this._mobHpBar)
         {
            this._mobHpBar = new CommonHpBar();
            addChild(this._mobHpBar);
         }
         this._mobHpBar.x = -CommonHpBar.BAR_WIDTH / 2;
         this._mobHpBar.y = -this.mobBmdHeight - CommonHpBar.BAR_HEIGHT - 2;
         this._mobNamePane.y = 2 + this._mobNamePane.paneHeight;
         this._mobHpBar.setHp(param1,100);
         this._crtHideHpBarTimeout = setTimeout(this.hideMobHpBar,10000);
      }
      
      public function get clientCombatMaxHp() : Number
      {
         var _loc1_:Number = this.mobInfo ? Math.max(1,this.mobInfo.maxHP) : 1;
         var _loc2_:MobJingYingInfo = null;
         if(this.jingyings)
         {
            for each(_loc2_ in this.jingyings)
            {
               if(_loc2_.attrType == 1)
               {
                  _loc1_ *= Math.max(1,_loc2_.value);
               }
               else if(_loc2_.attrType == 16)
               {
                  _loc1_ *= 3;
               }
            }
         }
         return Math.max(1,Math.round(_loc1_));
      }
      
      public function clearHpForPendingDeath() : void
      {
         this.percentHp = 0;
         if(this._crtHideHpBarTimeout != -1)
         {
            clearTimeout(this._crtHideHpBarTimeout);
            this._crtHideHpBarTimeout = -1;
         }
         this.hideMobHpBar();
      }
      
      protected function showFristAttriChangeTip() : void
      {
         var _loc1_:Object = null;
         var _loc2_:TextField = null;
         var _loc3_:TextFormat = null;
         var _loc4_:Sprite = null;
         if(this._aryAttriChangeTips.length > 0)
         {
            _loc1_ = this._aryAttriChangeTips.shift();
            _loc2_ = new TextField();
            _loc2_.selectable = _loc2_.mouseEnabled = false;
            _loc2_.autoSize = TextFieldAutoSize.LEFT;
            _loc3_ = new TextFormat();
            if(_loc1_["num"] >= 500)
            {
               _loc3_.size = 22;
            }
            else if(_loc1_["num"] >= 100)
            {
               _loc3_.size = 20;
            }
            else
            {
               _loc3_.size = 18;
            }
            _loc3_.bold = true;
            _loc3_.color = _loc1_.color;
            _loc2_.defaultTextFormat = _loc3_;
            _loc2_.setTextFormat(_loc3_);
            if(_loc1_.num != 0)
            {
               _loc2_.text = (_loc1_.tip || "") + "  " + (_loc1_.add ? "+" : "-") + " " + _loc1_.num;
            }
            else
            {
               _loc2_.text = _loc1_.tip || "";
            }
            if(_loc1_.num == 0 && _loc1_.tip == "")
            {
               _loc2_.text = CNCore.FIGHT_MISS;
            }
            _loc2_.filters = [new GlowFilter(0,0.6)];
            _loc4_ = new Sprite();
            _loc4_.addChild(_loc2_);
            _loc2_.x = -_loc2_.textWidth / 2;
            _loc2_.y = -_loc2_.textHeight / 2;
            addChild(_loc4_);
            _loc4_.y = -this.mobBmdHeight + 12;
            _loc4_.alpha = 0.2;
            if(_loc1_.num == 0 && _loc1_.tip == "")
            {
               TweenLite.to(_loc4_,TIME_ATTRI_CHANGE_TIP * 3 / 1000,{
                  "x":160,
                  "alpha":1,
                  "onComplete":this.onFinishTipLeftTween,
                  "onCompleteParams":[_loc4_]
               });
            }
            else
            {
               TweenLite.to(_loc4_,TIME_ATTRI_CHANGE_TIP * 3 / 1000,{
                  "y":-this.mobBmdHeight - 80 + 12,
                  "alpha":1,
                  "onComplete":this.onFinishTipUpTween,
                  "onCompleteParams":[_loc4_]
               });
            }
         }
      }
      
      public function set inControl(param1:Boolean) : void
      {
         this._ownProtector.writeIndex(1,param1 ? 1 : 0);
         if(!param1)
         {
            this.aiState = MonsterParameter.STATE_MOVE_FREE;
         }
      }
      
      override protected function applyGravity(param1:int) : void
      {
         super.applyGravity(param1);
      }
      
      private function onFinishTipDownTween(param1:Sprite) : void
      {
         removeChild(param1);
         param1 = null;
      }
      
      public function get petOwnerId() : int
      {
         return this._petOwnerId;
      }
      
      override protected function checkCollision(param1:int) : void
      {
         checkInit(param1);
         checkBounds();
         checkFoothold();
      }
      
      public function resumeAI() : void
      {
         this.AIStop = false;
      }
      
      public function get hasAttackActions() : Boolean
      {
         return this._hasAttackActions;
      }
      
      public function get hasFlyAction() : Boolean
      {
         return this._hasFlyAction;
      }
      
      public function standMonster() : void
      {
         this.movementAction = MobAction.stand;
         this.setVelocity({
            "x":0,
            "y":0
         });
         if(this.pathHandler)
         {
            this.pathHandler.isPathing = false;
         }
      }
      
      public function get hasSkillActions() : Boolean
      {
         return this._hasSkillActions;
      }
      
      override protected function setAction(param1:Number, param2:Boolean = true, param3:Boolean = true, param4:Boolean = false) : void
      {
         super.setAction(param1,param2,param3,param4);
      }
      
      public function get isSkill() : Boolean
      {
         return this._ownProtector.readIndex(3) == 1;
      }
      
      override public function showMouseOverEffect(param1:Boolean) : void
      {
         super.showMouseOverEffect(param1);
         var _loc2_:CursorManager = CursorManager.getInstance();
         if(this._isPetMonster)
         {
            if(param1)
            {
               _loc2_.showCursor("PetMonsterMouseOverEffect_Skin");
            }
            else
            {
               _loc2_.hideCursor("PetMonsterMouseOverEffect_Skin");
            }
         }
         else if(param1)
         {
            _loc2_.showCursor("MobMouseOverEffect_Skin",true);
         }
         else
         {
            _loc2_.hideCursor("MobMouseOverEffect_Skin");
         }
      }
      
      public function addAttackMonster(param1:int) : void
      {
         if(!this._attackMobs)
         {
            this._attackMobs = new Array();
         }
         var _loc2_:int = this._attackMobs.indexOf(param1);
         if(_loc2_ == -1)
         {
            this._attackMobs.push(param1);
         }
      }
      
      public function set angroAtPlayer(param1:Boolean) : void
      {
         this._ownProtector.writeIndex(0,param1 ? 1 : 0);
         if(Config.DEBUG_MONSTER)
         {
            if(param1)
            {
               this.filters = [new GlowFilter(255,1,16,16)];
            }
            else
            {
               this.filters = [];
            }
         }
      }
      
      override public function setVelocity(param1:Object, param2:Boolean = true) : void
      {
         if(param1.x != null && _velocity.x != param1.x)
         {
            _velocity.x = param1.x;
            if(param2)
            {
               invalidate(Invalidation.VELOCITY);
            }
         }
         if(param1.y != null && _velocity.y != param1.y)
         {
            _velocity.y = param1.y;
            if(param2)
            {
               invalidate(Invalidation.VELOCITY);
            }
         }
      }
      
      public function get hasDieAction() : Boolean
      {
         return this._hasDieAction;
      }
      
      override protected function onWalkToAir() : void
      {
         super.onWalkToAir();
      }
      
      protected function removeBuffEffect(param1:int) : void
      {
         var _loc2_:int = this.buffTypeApplyed.indexOf(param1);
         if(_loc2_ == -1)
         {
            return;
         }
         var _loc3_:FrameQueueAnimation = this.buffEffectDic[param1] as FrameQueueAnimation;
         if(Boolean(_loc3_) && this.buffEffectContainer.contains(_loc3_))
         {
            this.buffEffectContainer.removeChild(_loc3_);
         }
         delete this.buffEffectDic[param1];
         this.buffTypeApplyed.splice(_loc2_,1);
      }
      
      public function get isJingYing() : Boolean
      {
         return Boolean(this.jingyings) && this.jingyings.length > 0;
      }
      
      public function get skillActions() : Array
      {
         return this._skillActions;
      }
      
      override public function reset(param1:Object) : void
      {
         super.reset(param1);
         this.buff_loseMp = 0;
         this.buff_loseJump = false;
         this.buff_reduceAtk = 0;
         this.buff_reduceDef = 0;
         this.buff_reduceBsk = 0;
         this.buff_reduceAvd = 0;
         this.buff_reduceAtkSpeed = 0;
         this.buff_stun = 0;
         this.isUsedBySkillEffect = this._isPetMonster = this.isHit = this.AIStop = this.buff_loseJump = this.dieAnimationEnd = false;
         this._outerBodyRect = new Rectangle();
         var _loc2_:MonsterSpawnInfo = param1 as MonsterSpawnInfo;
         if(_loc2_)
         {
            this._monsterSpawnInfo = _loc2_;
            objectId = _loc2_.objectId;
            this._mobId = _loc2_.id;
            this.forcedSkills = _loc2_.forcedSkills;
            this.jingyings = _loc2_.jingYings;
            this.monsterAnimation.reset();
            this.monsterAnimation.skin = this._mobId;
            animation.setAction(MobAction.stand);
            animation.play();
            this.initializeLook(this.mobId);
         }
      }
      
      public function getMobName() : String
      {
         return StringTool.getMobString(this.mobId);
      }
      
      protected function tickHitAndDie(param1:int) : void
      {
         if(!isDie && this.isHit && action != MobAction.hit1 && !this.isDoingAttackAction())
         {
            this.setAction(MobAction.hit1,true,false,true);
            this.isHit = false;
            frame = 0;
         }
         if(action == MobAction.hit1 && hasReachedAnimationEnd() && currFoothold != null && grounded == true)
         {
            this.setAction(MobAction.stand,true,true);
            this.isHit = false;
            this.setVelocity({
               "x":0,
               "y":0
            });
         }
         if(isDie && !this.isUsedBySkillEffect && action != MobAction.die1)
         {
            this.setAction(MobAction.die1,true,false);
         }
         if(action == MobAction.die1 && hasReachedAnimationEnd())
         {
            pause = true;
            this.dieAnimationEnd = true;
         }
      }
      
      override public function set movementAction(param1:int) : void
      {
         if(this.isHit && param1 != MobAction.hit1)
         {
            return;
         }
         super.movementAction = param1;
      }
      
      override public function get headPoint() : Point
      {
         return (animation as MonsterSprite).headPoint;
      }
      
      public function getCanPetMonsterCapture() : int
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Pet,this._petlink);
         var _loc2_:int = int(int(ObjectAccessor.getFromObject(_loc1_,["info","carryLevel"])) || 0);
         var _loc3_:Boolean = API.dataCenter.stats.level >= _loc2_;
         if(!_loc3_)
         {
            return 1;
         }
         if(this.petOwnerId != API.dataCenter.playerId && this.petOwnerId != 0)
         {
            return 2;
         }
         return 0;
      }
      
      public function hit() : void
      {
         this.isHit = true;
      }
      
      public function get attackActions() : Array
      {
         return this._attackActions;
      }
      
      public function getMobNameStrShow() : RoleNamePane
      {
         var _loc1_:String = null;
         var _loc2_:uint = 0;
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         var _loc7_:Boolean = false;
         var _loc8_:String = null;
         var _loc9_:String = null;
         var _loc10_:String = null;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc13_:Sprite = null;
         if(this._isPetMonster)
         {
            _loc5_ = ImgUtil.getImg(ImgType.Pet,this._petlink);
            _loc6_ = int(int(ObjectAccessor.getFromObject(_loc5_,["info","carryLevel"])) || 0);
            _loc7_ = API.dataCenter.stats.level >= _loc6_;
            _loc8_ = CNCore.CHAR_NAME_CAPTURE;
            _loc9_ = StringTool.getMobString(this.mobId);
            _loc10_ = "[LV" + _loc6_ + "]";
            _loc1_ = _loc8_ + _loc9_ + _loc10_;
            if(!_loc7_)
            {
               _loc2_ = 16711680;
            }
            else
            {
               _loc2_ = PetAptitude.getApitudeColor(this.petAptitude);
            }
         }
         else
         {
            _loc10_ = " " + CNCore.CHAR_NAME_LEVEL.replace("%1",this.mobInfo.level);
            _loc1_ = this.getMobName() + _loc10_;
            _loc11_ = this.mobInfo.level;
            _loc12_ = int(API.dataCenter.stats.level);
            if(_loc11_ >= _loc12_ - 5 && _loc11_ <= _loc12_ + 5)
            {
               _loc2_ = 51543;
            }
            else if(_loc11_ > _loc12_ + 5 && _loc11_ < _loc12_ + 10)
            {
               _loc2_ = 16750866;
            }
            else if(_loc11_ > _loc12_ - 10 && _loc11_ < _loc12_ - 5)
            {
               _loc2_ = 16777215;
            }
            else if(_loc11_ >= _loc12_ + 10)
            {
               _loc2_ = 16711680;
            }
            else
            {
               _loc2_ = 8424071;
            }
         }
         var _loc3_:int = 0;
         switch(this.spawnInfo.attackColor)
         {
            case AttackColor.GREEN:
               _loc3_ = Job0.XueJiBanBuff2;
               break;
            case AttackColor.YELLOW:
               _loc3_ = Job0.XueJiBanBuff1;
         }
         var _loc4_:RoleNamePane = new RoleNamePane(_loc2_);
         _loc4_.text = _loc1_;
         if(_loc3_)
         {
            _loc13_ = PicTool.getSkillPic(_loc3_);
            _loc13_.scaleX = _loc13_.scaleY = 18 / 34;
            _loc4_.addChild(_loc13_);
            _loc13_.x = -10;
         }
         if(this.spawnInfo.invincible)
         {
            animation.alpha = 0.5;
         }
         return _loc4_;
      }
      
      override public function tick(param1:int) : void
      {
         this.pastTime += param1;
         if(this.pastTime < this.tickDelay)
         {
            return;
         }
         if(Boolean(API.world.maploading) && this.inControl)
         {
            return;
         }
         _positionChange = false;
         var _loc2_:Boolean = false;
         if(DisplayUtil.outOfStage(this,false))
         {
            _loc2_ = true;
         }
         if(_loc2_)
         {
            if(API.targetHandler.curTarget == this)
            {
               API.targetHandler.curTarget = null;
            }
            if(API.targetHandler.viewTarget == this)
            {
               API.targetHandler.viewTarget = null;
            }
            if(API.targetHandler.mouseOverTarget == this)
            {
               API.targetHandler.mouseOverTarget = null;
            }
            this.visible = false;
         }
         else
         {
            this.visible = true;
         }
         if(this.speakPane)
         {
            this.speakPane.x = x;
            this.speakPane.y = y - this.mobBmdHeight - 2;
         }
         var _loc3_:Boolean = movementAction != MobAction.move && movementAction != MobAction.jump && currFoothold != null;
         if(isHitAway)
         {
            _loc3_ = false;
         }
         oldFoothold = currFoothold;
         if(currFoothold)
         {
            floor = currFoothold.floor;
         }
         oldVelocity = _velocity.clone();
         if(_controller)
         {
            _controller.tick(param1);
         }
         if(this.pathHandler)
         {
            this.pathHandler.tick(param1);
         }
         if(Boolean(this._sampler) && this.inControl)
         {
            this._sampler.tick(param1);
         }
         if(!_loc3_)
         {
            this.applyGravity(param1);
         }
         if(!_loc3_)
         {
            this.checkCollision(param1);
         }
         if(this.inControl && Boolean(_controller))
         {
            _controller.tickEnd(param1);
         }
         if(!_loc3_)
         {
            this.applyVelocity(param1);
         }
         if(!_loc3_)
         {
            checkAbyss(param1);
         }
         if(!(Boolean(API.world.maploading) || _loc2_ && !isDie))
         {
            this.tickAnimation(param1);
         }
         if(this.bianyiOrBossEffect)
         {
            this.bianyiOrBossEffect.visible = !_loc2_ && !isDie;
            if(this.bianyiOrBossEffect.visible)
            {
               this.bianyiOrBossEffect.x = this.x;
               this.bianyiOrBossEffect.y = this.y;
               this.bianyiOrBossEffect.tick(param1);
            }
         }
         if(this.isDebug_m && this.bodyRect != null)
         {
            this._rangeShade.x = this.bodyRect.x;
            this._rangeShade.y = this.bodyRect.y;
            this._rangeShade.width = this.bodyRect.width;
            this._rangeShade.height = this.bodyRect.height;
            this._objIdText.text = objectId.toString();
            this._objIdText.x = this.bodyRect.x;
            this._objIdText.y = this.bodyRect.y;
            this._objIdText.width = this.bodyRect.width;
         }
         var _loc4_:Boolean = true;
         if(_loc2_)
         {
            _loc4_ = false;
         }
         else if(currFoothold == oldFoothold && inLayerNow)
         {
            _loc4_ = false;
         }
         if(_loc4_)
         {
            this.tikcLayer(param1);
         }
         if(this.timeLeftAttriChangeTip > 0)
         {
            this.timeLeftAttriChangeTip -= param1;
         }
         if(this.timeLeftAttriChangeTip <= 0 && Boolean(this._aryAttriChangeTips) && this._aryAttriChangeTips.length > 0 && tryConsumeAttriChangeTipBudget())
         {
            this.showFristAttriChangeTip();
            this.timeLeftAttriChangeTip = 400;
         }
      }
      
      public function get hasMoveAction() : Boolean
      {
         return this._hasMove;
      }
      
      override protected function movementAction2Action(param1:int) : int
      {
         return param1;
      }
      
      public function applyMonsterStatus(param1:CocoBuffStatList, param2:int) : void
      {
         var _loc5_:CocoBuffStat = null;
         var _loc6_:Boolean = false;
         var _loc7_:Object = null;
         var _loc8_:Object = null;
         var _loc9_:FrameQueueAnimation = null;
         var _loc10_:FrameQueueAnimation = null;
         var _loc3_:int = 0;
         var _loc4_:int = int(param1.length);
         while(_loc3_ < _loc4_)
         {
            _loc5_ = param1[_loc3_] as CocoBuffStat;
            _loc6_ = _loc5_.skillId < 1000;
            _loc5_.value *= 100;
            switch(_loc5_.type)
            {
               case CocoBuffStatType.ADD_ATK:
                  if(_loc5_.value == 100)
                  {
                     addDebuffIcon(_loc5_.skillId,_loc5_.type,_loc6_);
                  }
                  break;
               case CocoBuffStatType.DAMAGE_REDUCE:
                  if(_loc5_.value == 100)
                  {
                     addDebuffIcon(_loc5_.skillId,_loc5_.type,_loc6_);
                  }
                  break;
               case CocoBuffStatType.DAMAGE_REFLECT:
               case CocoBuffStatType.PET_SHUILONGDUN:
                  if(_loc5_.value == 100)
                  {
                     addDebuffIcon(_loc5_.skillId,_loc5_.type,_loc6_);
                  }
                  break;
               case CocoBuffStatType.IGNORE_DEF:
               case CocoBuffStatType.PET_RONGYANYU:
                  if(_loc5_.value == 100)
                  {
                     addDebuffIcon(_loc5_.skillId,_loc5_.type,_loc6_);
                  }
                  break;
               case CocoBuffStatType.LOSE_JUMP:
               case CocoBuffStatType.PET_LOSE_JUMP:
                  this.buff_loseJump = true;
                  addDebuffIcon(_loc5_.skillId,_loc5_.type,_loc6_);
                  break;
               case CocoBuffStatType.LOSE_EQ_ATK:
               case CocoBuffStatType.PET_LOSE_EQ_ATK:
                  addDebuffIcon(_loc5_.skillId,_loc5_.type,_loc6_);
                  break;
               case CocoBuffStatType.LOSE_EQ_DEF:
               case CocoBuffStatType.PET_LOSE_EQ_DEF:
                  addDebuffIcon(_loc5_.skillId,_loc5_.type,_loc6_);
                  break;
               case CocoBuffStatType.LOSE_MP:
               case CocoBuffStatType.TIAN_ZHAO:
               case CocoBuffStatType.PET_LOSE_MP:
                  this.buff_loseMp = 1;
                  addDebuffIcon(_loc5_.skillId,_loc5_.type,_loc6_);
                  break;
               case CocoBuffStatType.POISON:
               case CocoBuffStatType.PET_POISON:
                  addDebuffIcon(_loc5_.skillId,_loc5_.type,_loc6_);
                  TraceUtil.debugTrace("buff:中毒");
                  break;
               case CocoBuffStatType.REDUCE_ATK:
               case CocoBuffStatType.PET_REDUCE_ATK:
                  this.buff_reduceAtk = _loc5_.value;
                  addDebuffIcon(_loc5_.skillId,_loc5_.type,_loc6_);
                  TraceUtil.debugTrace("buff:减攻击");
                  break;
               case CocoBuffStatType.REDUCE_DEF:
               case CocoBuffStatType.PET_REDUCE_DEF:
                  this.buff_reduceDef = _loc5_.value;
                  addDebuffIcon(_loc5_.skillId,_loc5_.type,_loc6_);
                  TraceUtil.debugTrace("buff:减防御");
                  break;
               case CocoBuffStatType.REDUCE_BSK:
               case CocoBuffStatType.PET_REDUCE_BSK:
                  this.buff_reduceBsk = _loc5_.value;
                  addDebuffIcon(_loc5_.skillId,_loc5_.type,_loc6_);
                  TraceUtil.debugTrace("buff:减暴击");
                  break;
               case CocoBuffStatType.REDUCE_AVD:
               case CocoBuffStatType.PET_REDUCE_AVD:
                  this.buff_reduceAvd = _loc5_.value;
                  addDebuffIcon(_loc5_.skillId,_loc5_.type,_loc6_);
                  TraceUtil.debugTrace("buff:减闪避");
                  break;
               case CocoBuffStatType.REDUCE_ATK_SPEED:
               case CocoBuffStatType.PET_REDUCE_ATK_SPEED:
                  this.buff_reduceAtkSpeed = _loc5_.value;
                  addDebuffIcon(_loc5_.skillId,_loc5_.type,_loc6_);
                  TraceUtil.debugTrace("buff:减攻速");
                  break;
               case CocoBuffStatType.SLOW:
               case CocoBuffStatType.PET_SLOW:
                  this.realSpeedFactor = walkSpeedFactor > this.realSpeedFactor ? walkSpeedFactor : this.realSpeedFactor;
                  this.slowFactor_ = walkSpeedFactor = this.realSpeedFactor * (100 - _loc5_.value) / 100;
                  addDebuffIcon(_loc5_.skillId,_loc5_.type,_loc6_);
                  TraceUtil.debugTrace("buff:减速");
                  break;
               case CocoBuffStatType.FIX_SLOW:
                  this.realSpeedFactor = walkSpeedFactor > this.realSpeedFactor ? walkSpeedFactor : this.realSpeedFactor;
                  this.fixSlowFactor_ = walkSpeedFactor = 0.7;
                  addDebuffIcon(_loc5_.skillId,_loc5_.type,_loc6_);
                  TraceUtil.debugTrace("buff:固定减速");
                  break;
               case CocoBuffStatType.STUN:
               case CocoBuffStatType.PET_STUN:
               case CocoBuffStatType.PET_NIUGUIZHIWO:
                  this.buff_stun = 1;
                  addDebuffIcon(_loc5_.skillId,_loc5_.type,_loc6_);
                  break;
               case CocoBuffStatType.ATK_BUFF:
                  addDebuffIcon(_loc5_.skillId,_loc5_.type,_loc6_);
                  TraceUtil.debugTrace("buff:持续造成伤害");
            }
            if(this.buffTypeApplyed.indexOf(_loc5_.type) != -1)
            {
               if(this.buffEffectDic[_loc5_.type])
               {
                  _loc9_ = this.buffEffectDic[_loc5_] as FrameQueueAnimation;
                  _loc9_.gotoAndPlay(0);
               }
            }
            else
            {
               _loc7_ = PicTool.getSkillObject(_loc5_.skillId);
               _loc8_ = ObjectAccessor.getFromObject(_loc7_,"mob");
               if(_loc8_)
               {
                  this.buffTypeApplyed.push(_loc5_.type);
                  _loc10_ = new FrameQueueAnimation();
                  _loc10_.data = _loc8_;
                  this.buffEffectDic[_loc5_.type] = _loc10_;
                  this.buffEffectContainer.addChild(_loc10_);
               }
            }
            _loc3_++;
         }
         this.buffEffectContainer.y = -this.mobBmdHeight - 5;
      }
      
      public function stopAI() : void
      {
         var _loc1_:Object = controller;
         if(_loc1_.hasOwnProperty("stopAI"))
         {
            _loc1_.stopAI();
         }
      }
      
      public function get angroAtPlayer() : Boolean
      {
         return this._ownProtector.readIndex(0) == 1;
      }
      
      override public function globalClick() : void
      {
         this.onMouseSelect(null);
      }
      
      private function _onLoadMobData(param1:DatManagerEvent = null) : void
      {
         var _loc5_:String = null;
         if(param1 != null)
         {
            if(param1.datType != ImgType.Mob)
            {
               return;
            }
            this._mobData = PicTool.getMonsterObject(this.mobId);
            if(this._mobData == null)
            {
               return;
            }
         }
         DatManager.getInstance().removeEventListener(DatManagerEvent.DATCOMPLETE,this._onLoadMobData);
         this._mobInfo = MobInfo.getFromMobData(this._mobData);
         if(this._monsterSpawnInfo.attackedByMob)
         {
            this._mobInfo.ai = 2;
         }
         TraceUtil.debugTrace((animation as MonsterSprite).bodyRect);
         if(this._monsterSpawnInfo.firstAttack >= 0)
         {
            this._mobInfo.firstAttack = this._monsterSpawnInfo.firstAttack;
         }
         this._isPetMonster = Boolean(this._mobData.info) && Boolean(this._mobData.info.petLink) && this._mobData.info.petLink > 0;
         if(this._isPetMonster)
         {
            this._petlink = this._mobData.info.petLink;
            this._petAptitude = this._monsterSpawnInfo.petAptitude;
         }
         var _loc2_:int = ObjectAccessor.getFromObject(this._mobData,["info","boss"]);
         if(_loc2_ == 1 || _loc2_ == 2 || this.jingyings != null && this.jingyings.length > 0)
         {
            _loc5_ = _loc2_ == 1 ? "Effect_BossGuanHuan" : "Effect_BianYiGuanHuan";
            this.bianyiOrBossEffect = new AuraLayerItem(_loc5_);
            this.bianyiOrBossEffect.autoTick = false;
            this.bianyiOrBossEffect.fps = 40;
            if(this.mobId == 6000001 || this.mobId == 6000000)
            {
               this.bianyiOrBossEffect.scaleX = 168 * 2 / 76;
               this.bianyiOrBossEffect.scaleY = 40 * 2 / 76;
            }
            else if(_loc2_ == 1)
            {
               this.bianyiOrBossEffect.scaleX = 168 / 76;
               this.bianyiOrBossEffect.scaleY = 40 / 76;
            }
            else
            {
               this.bianyiOrBossEffect.scaleX = 118 / 126;
               this.bianyiOrBossEffect.scaleY = 28 / 126;
            }
            this.bianyiOrBossEffect.mouseEnabled = this.bianyiOrBossEffect.mouseChildren = false;
            this.layerAura();
         }
         this.addJingyingIcons();
         this._mobNamePane = this.getMobNameStrShow();
         addChild(this._mobNamePane);
         this._mobNamePane.y = 2 + this._mobNamePane.paneHeight;
         var _loc3_:Array = this.monsterAnimation.allActions;
         this._hasJumpAction = _loc3_.indexOf(MobAction.ActionName[MobAction.jump]) != -1;
         this._hasFlyAction = _loc3_.indexOf(MobAction.ActionName[MobAction.fly]) != -1;
         this._hasMove = _loc3_.indexOf(MobAction.ActionName[MobAction.move]) != -1;
         if(_loc3_.indexOf(MobAction.ActionName[MobAction.stand]) != -1)
         {
            this._hasStandAction = true;
         }
         this._skillActions = [];
         if(_loc3_.indexOf(MobAction.ActionName[MobAction.skill1]) != -1)
         {
            this._hasSkillActions = true;
            this._skillActions.push(MobAction.ActionName[MobAction.skill1]);
         }
         if(_loc3_.indexOf(MobAction.ActionName[MobAction.skill2]) != -1)
         {
            this._hasSkillActions = true;
            this._skillActions.push(MobAction.ActionName[MobAction.skill2]);
         }
         if(_loc3_.indexOf(MobAction.ActionName[MobAction.skill3]) != -1)
         {
            this._hasSkillActions = true;
            this._skillActions.push(MobAction.ActionName[MobAction.skill3]);
         }
         if(_loc3_.indexOf(MobAction.ActionName[MobAction.skill4]) != -1)
         {
            this._hasSkillActions = true;
            this._skillActions.push(MobAction.ActionName[MobAction.skill4]);
         }
         if(_loc3_.indexOf(MobAction.ActionName[MobAction.skill16]) != -1)
         {
            this._hasSkillActions = true;
            this._skillActions.push(MobAction.ActionName[MobAction.skill16]);
         }
         this._attackActions = [];
         if(_loc3_.indexOf(MobAction.ActionName[MobAction.attack1]) != -1)
         {
            this._hasAttackActions = true;
            this._attackActions.push(MobAction.ActionName[MobAction.attack1]);
         }
         if(_loc3_.indexOf(MobAction.ActionName[MobAction.attack2]) != -1)
         {
            this._hasAttackActions = true;
            this._attackActions.push(MobAction.ActionName[MobAction.attack2]);
         }
         if(_loc3_.indexOf(MobAction.ActionName[MobAction.attack3]) != -1)
         {
            this._hasAttackActions = true;
            this._attackActions.push(MobAction.ActionName[MobAction.attack3]);
         }
         if(_loc3_.indexOf(MobAction.ActionName[MobAction.attack4]) != -1)
         {
            this._hasAttackActions = true;
            this._attackActions.push(MobAction.ActionName[MobAction.attack4]);
         }
         this._hasMissAction = _loc3_.indexOf(MobAction.ActionName[MobAction.miss]) != -1;
         this._dieActions = [];
         if(_loc3_.indexOf(MobAction.ActionName[MobAction.die1]) != -1)
         {
            this._hasDieAction = true;
            this._dieActions.push(MobAction.ActionName[MobAction.die1]);
         }
         if(_loc3_.indexOf(MobAction.ActionName[MobAction.die2]) != -1)
         {
            this._hasDieAction = true;
            this._dieActions.push(MobAction.ActionName[MobAction.die2]);
         }
         if(_loc3_.indexOf(MobAction.ActionName[MobAction.dieF]) != -1)
         {
            this._hasDieAction = true;
            this._dieActions.push(MobAction.ActionName[MobAction.dieF]);
         }
         this._regenActions = [];
         if(_loc3_.indexOf(MobAction.ActionName[MobAction.regen]) != -1)
         {
            this._hasRegenAction = true;
            this._regenActions.push(MobAction.ActionName[MobAction.regen]);
         }
         if(_loc3_.indexOf(MobAction.ActionName[MobAction.regen1]) != -1)
         {
            this._hasRegenAction = true;
            this._regenActions.push(MobAction.ActionName[MobAction.regen1]);
         }
         if(_loc3_.indexOf(MobAction.ActionName[MobAction.regen2]) != -1)
         {
            this._hasRegenAction = true;
            this._regenActions.push(MobAction.ActionName[MobAction.regen2]);
         }
         this._hasChaseAction = _loc3_.indexOf(MobAction.ActionName[MobAction.chase]) != -1;
         var _loc4_:int = this.mobInfo.speed;
         this.walkSpeedFactor = 1.4 * _loc4_ / 100;
         this.movementAction = this.hasStandAction ? MobAction.stand : int(this.monsterAnimation[0]);
         if(this._monsterSpawnInfo.firstAttack >= 0)
         {
            this.mobInfo.firstAttack = this._monsterSpawnInfo.firstAttack;
         }
         this.x = this._monsterSpawnInfo.position.x;
         this.y = this._monsterSpawnInfo.position.y;
         if(param1 != null)
         {
            this.addToSmallMap();
         }
         if(this.inControl && (controller == null || controller is MobCommandController))
         {
            controller = MobControllerFactory.getController(this.mobInfo.ai,this);
         }
      }
      
      public function isDoingAttackAction() : Boolean
      {
         return MobAction.isAttack(action);
      }
      
      public function updateInvincible(param1:Boolean, param2:Boolean = false) : void
      {
         if(param2 || this.spawnInfo.invincible != param1)
         {
            this.spawnInfo.invincible = param1;
            if(param1)
            {
               animation.alpha = 0.5;
            }
            else
            {
               animation.alpha = 1;
            }
         }
      }
      
      public function get mobInfo() : MobInfo
      {
         return this._mobInfo;
      }
      
      public function canJumpNow() : Boolean
      {
         if(this.mobInfo != null)
         {
            return Boolean(this.mobInfo.canJump) && !this.buff_loseJump;
         }
         return false;
      }
      
      public function get hasRegenAction() : Boolean
      {
         return this._hasRegenAction;
      }
      
      public function get petAptitude() : int
      {
         return this._petAptitude;
      }
      
      override protected function createAnimation() : void
      {
         animation = new MonsterSprite();
         addChild(animation);
         this.monsterAnimation.skin = this._mobId;
         animation.setAction(MobAction.stand);
         animation.play();
      }
      
      public function addToSmallMap() : void
      {
         var _loc1_:String = null;
         if(API.world.smallMapHandler.hideMob != 1 && this._mobData != null)
         {
            API.smallMapHandler.addMob(this);
            if(this.mobInfo.boss == 1 || this.mobInfo.boss == 2)
            {
               _loc1_ = StringTool.getMobString(this._mobId);
               API.ui.content.noticePnl.addNotice(CN.replaceString(CNCore.HINT_APPEAR_MONSTER,_loc1_,API.characterHandler.getPostionStrFromPos(x,y)));
            }
            if(StringTool.isMonsterAMouse(this._mobId))
            {
               API.ui.content.noticePnl.addNotice(CN.replaceString(CNCore.HINT_APPEAR_MOUSE,API.characterHandler.getPostionStrFromPos(x,y)));
            }
         }
      }
   }
}

