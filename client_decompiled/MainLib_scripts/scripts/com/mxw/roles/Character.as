package com.mxw.roles
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.config.SysCfg;
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.language.CNCore;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.DisplayUtil;
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.common.sound.SoundConstants;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtilCore;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.CommonHpBar;
   import com.mxw.common.ui.PlayerHintTip;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.common.ui.aLayer.ALayerType;
   import com.mxw.common.ui.chat.ChatBalloon;
   import com.mxw.data.SpawnPlayerInfo;
   import com.mxw.data.enums.CocoStatType;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.data.item.EquippedInfo;
   import com.mxw.data.skill.SkillJingJie;
   import com.mxw.game.client.DataCenter;
   import com.mxw.map.data.Foothold;
   import com.mxw.map.data.MapDataHelper;
   import com.mxw.map.data.MapTip;
   import com.mxw.map.data.Portal;
   import com.mxw.roles.aura.AuraLayerItem;
   import com.mxw.roles.avatar.CharacterSprite;
   import com.mxw.roles.avatar.PaiHangTipPane;
   import com.mxw.roles.avatar.RoleNamePane;
   import com.mxw.roles.controllers.AbstractController;
   import com.mxw.roles.controllers.KeyController;
   import com.mxw.roles.controllers.PlayerController;
   import com.mxw.roles.data.WeaponInfo;
   import com.mxw.roles.enums.Action;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.roles.enums.MovementStatus;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import com.mxw.roles.samplers.Sampler;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.controls.muyedazhan.MuYeDaZhanManager;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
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
   
   public class Character extends AbstractLifeObject
   {
      
      public static const TIME_SPEAK:int = 5000;
      
      public static const COMBO_TIME:int = 1000;
      
      public static const TIME_ATTRI_CHANGE_TIP:int = 200;
      
      protected var _bodyRect:Rectangle = new Rectangle(-27,-95,54,95);
      
      public var hitTip:MapTip;
      
      private var _isPvpProtected:Boolean = false;
      
      protected var _headPoint:Point = new Point(0,-95);
      
      public var _bellEffect:AuraLayerItem;
      
      public var prePosionBeforeDoubleHeal:Point;
      
      private var _namePrifix:String = "";
      
      private var skillEffectDic_:Dictionary;
      
      public var showHuSongIcon:Boolean;
      
      public var healOriY:int;
      
      protected var _huSongLevelIcon:MovieClip;
      
      protected var _outerBodyRect:Rectangle = new Rectangle();
      
      private var _nameMain:String = "";
      
      private var _bellNum:Sprite;
      
      private var _isGuajiProtected:Boolean = false;
      
      private var oldClimbing:Boolean;
      
      protected var _paihangTipPane:PaiHangTipPane;
      
      private var _crtCharXLeft:Number = 0;
      
      private var _copyEnterTimerLeft:int;
      
      protected var _charinfo:SpawnPlayerInfo;
      
      protected var _skillJingJieClip:MovieClip;
      
      protected var _playerHintTip:PlayerHintTip = null;
      
      protected var _chenghaoPane:RoleNamePane = null;
      
      protected var _nowShowHpBar:Boolean = false;
      
      protected var _barMaxHp:int = 0;
      
      private var _nowWarFieldTimeshow:int = -1;
      
      private var hasHadShenQiList:Boolean = false;
      
      private var timeLeftAttriChangeTip:int = 0;
      
      protected var _hitCoolTime:int = 1000;
      
      private var isPlayer:Boolean;
      
      private var _nowMaiDelayExploding:Boolean = false;
      
      private var nowAliveCountDownNum:int;
      
      protected var nowComboAction:Array;
      
      private var aliveCountDownTimeLeft:int;
      
      public var healSinTime:int = 0;
      
      protected var _sampler:Sampler;
      
      private var _timeoutPlayerHint:int = -1;
      
      public var cameraTurnThisTick:Boolean = false;
      
      private var _aryAttriChangeTips:Array;
      
      protected var _hpBar:CommonHpBar = null;
      
      protected var _hitPastTime:int;
      
      protected var _healPartnerId:int;
      
      protected var _nowShowSpeakPane:Boolean = false;
      
      protected var _maiCountEffect:FrameQueueAnimation;
      
      private var _maiNum:MovieClip;
      
      protected var _isHit:Boolean = false;
      
      private var sptfShow:Sprite;
      
      private var _maiLastTime:int;
      
      protected var _crtTimeOut:int = -1;
      
      private var _crtCharXRight:Number = 0;
      
      private var timer:Timer = new Timer(5000,1);
      
      protected var _bodyAttackChecker:AbstractController;
      
      protected var _muYeZhanTitlePane:Sprite;
      
      protected var nowComboIndex:int;
      
      private var _nowCopyEnterClock:Boolean = false;
      
      public var _shenqiEffect:AuraLayerItem;
      
      private var _nowWarFieldClock:Boolean = false;
      
      private var _shenqiId:int = 0;
      
      private var _lastCharHeight:int = 0;
      
      public var _lianZhanEffect:AuraLayerItem;
      
      private var _maiLastPt:Boolean;
      
      private var _namestuffix:String = "";
      
      private var healQueueAnimation:FrameQueueAnimation;
      
      protected var _banghuiFlgStyle:MovieClip;
      
      protected var _barHp:int = 0;
      
      private var _showStatInSmallMap:int = 0;
      
      protected var _banghuiPane:RoleNamePane = null;
      
      private var _warFieldTimerLeft:int = -1;
      
      protected var charSpeakPane:ChatBalloon;
      
      private var _copyText:String;
      
      public var lastAttacker:Monster;
      
      protected var _statusIconPane:Sprite;
      
      private var _nowCopyTimeshow:int = 0;
      
      private var _isFlagFighting:Boolean;
      
      public var healMain:Boolean = false;
      
      public var _rushing:Boolean = false;
      
      protected var _xieLunYanClip:MovieClip;
      
      private var _nowAliveCountingDown:Boolean = false;
      
      protected var _nowShowPlayerHint:Boolean = false;
      
      private var _namestuffix2:String = "";
      
      protected var _charTouchUpRect:Rectangle = new Rectangle(-27,-120,54,120);
      
      private var _crtCharHeight:Number = 0;
      
      protected var nowComboLeftTime:int;
      
      protected var _namePane:RoleNamePane = null;
      
      private var _nowColorNumber:int;
      
      private var _afterimageEnabled:Boolean = false;
      
      private var _afterimageTimer:int = 0;
      
      private var _afterimageInterval:int = 80;
      
      private var _afterimageDuration:Number = 1;
      
      private var _afterimageInitAlpha:Number = 0.7;
      
      private var _afterimageMax:int = 8;
      
      private var _afterimageList:Array = [];
      
      private var _afterimageCheckTimer:int = 0;
      
      private var _afterimageLastItemId:int = -1;
      
      public function Character(param1:Boolean = false)
      {
         this.isPlayer = param1;
         super();
         this.mouseEnabled = false;
         animation.mouseEnabled = false;
         this._namePane = new RoleNamePane(param1 ? 16776960 : 16777215);
         this._banghuiPane = new RoleNamePane(4059383);
         this._chenghaoPane = new RoleNamePane(4059383);
         this._statusIconPane = new Sprite();
         this._namePane.mouseEnabled = this._chenghaoPane.mouseEnabled = this._banghuiPane.mouseEnabled = this._statusIconPane.mouseEnabled = false;
         addChild(this._namePane);
         addChild(this._banghuiPane);
         addChild(this._chenghaoPane);
         addChild(this._statusIconPane);
         this.adjustLayer();
         this._nowShowPlayerHint = this._nowShowSpeakPane = false;
         if(!param1)
         {
            this.characterAnimation.interactiveSprite.addEventListener(MouseEvent.CLICK,this.onClickCharacter);
            this.setAnimationVisible(!SysCfg.getInstance().hideCharAnimation);
            this.setNamePaneVisible(!SysCfg.getInstance().hideCharName);
         }
      }
      
      protected function tickMaiDelay(param1:int) : void
      {
         var _loc2_:int = 0;
         if(this._nowMaiDelayExploding)
         {
            this._maiLastTime -= param1;
            if(this._maiLastTime > 0)
            {
               _loc2_ = Math.ceil(this._maiLastTime * 1 / 1000);
               if(this._nowColorNumber != _loc2_)
               {
                  if(this._maiNum)
                  {
                     removeChild(this._maiNum);
                     this._maiNum = null;
                  }
                  this._nowColorNumber = _loc2_;
                  this._maiNum = API.characterHandler.getColorNumMai(_loc2_);
                  addChild(this._maiNum);
                  this.adjustLayer();
                  this._maiNum.y = -this._crtCharHeight - 5;
               }
            }
            else if(this._maiLastTime <= 0)
            {
               if(this.isPlayer)
               {
                  if(!API.dataCenter.nowEquipShiZhuang)
                  {
                     API.soundPlayer.play(SoundConstants.GetMaiSound(API.dataCenter.playerJob));
                  }
               }
               API.characterHandler.addExploreEffect(this,!this._maiLastPt);
               this.stopMaiDelayExplode();
            }
         }
      }
      
      public function get isHit() : Boolean
      {
         return this._isHit;
      }
      
      public function showLingQi(param1:Boolean) : void
      {
         (animation as CharacterSprite).showLingQi = param1;
      }
      
      public function addSkillEffect(param1:int) : void
      {
         if(!this.skillEffectDic_)
         {
            this.skillEffectDic_ = new Dictionary();
         }
         if(this.skillEffectDic_[param1])
         {
            return;
         }
         var _loc2_:Object = SkillDataTool.getEffectObejct(param1,1);
         var _loc3_:FrameQueueAnimation = null;
         if(_loc2_)
         {
            _loc3_ = new FrameQueueAnimation(true);
            _loc3_.data = _loc2_;
         }
         _loc3_.mouseChildren = _loc3_.mouseEnabled = false;
         addChild(_loc3_);
         this.skillEffectDic_[param1] = _loc3_;
      }
      
      public function set charinfo(param1:SpawnPlayerInfo) : void
      {
         var _loc3_:String = null;
         var _loc4_:EquippedInfo = null;
         this._charinfo = param1;
         var _loc2_:CharacterSprite = animation as CharacterSprite;
         _loc2_.clearEquip();
         _loc2_.skin = param1.look.skinColor;
         _loc2_.face = param1.look.face;
         _loc2_.lingQiFace = param1.look.lingEquip;
         _loc2_.lingQiColor = param1.look.lingQiColor;
         for each(_loc4_ in param1.look.myEquipments)
         {
            _loc3_ = EquipmentPosition.getAttriNameFromPos(_loc4_.position);
            if((_loc2_ as Object).hasOwnProperty(_loc3_))
            {
               _loc2_[_loc3_] = _loc4_.itemId;
            }
         }
      }
      
      public function updateCharState() : void
      {
         if(Boolean(this._shenqiEffect) && !API.map.nowInMuVsXiao)
         {
            this._showStatInSmallMap = 4;
            return;
         }
         if(this._bellEffect)
         {
            this._showStatInSmallMap = 4;
            return;
         }
         if(KuaFuManager.getInstance().channelType == KuaFuManager.CHANNELTYPE_JINGJI)
         {
            this._showStatInSmallMap = KuaFuManager.getInstance().getJingJiStat(this._charinfo.charId);
            return;
         }
         if(MuYeDaZhanManager.getInstance().isInMuYeDaZhan)
         {
            this._showStatInSmallMap = MuYeDaZhanManager.getInstance().getPlayerState(this._charinfo.charId);
            return;
         }
         if(API.map.nowInMuVsXiao)
         {
            this._showStatInSmallMap = 1;
            return;
         }
         if(API.dataCenter.isInTroop(objectId))
         {
            this._showStatInSmallMap = 1;
            return;
         }
         if(API.characterHandler.isPlayerMyFriend(objectId))
         {
            this._showStatInSmallMap = 3;
            return;
         }
         this._showStatInSmallMap = 0;
      }
      
      public function get sampler() : Sampler
      {
         return this._sampler;
      }
      
      public function set isHit(param1:Boolean) : void
      {
         if(param1)
         {
            if(!this.rushing)
            {
               this._isHit = param1;
            }
         }
         else
         {
            this._isHit = param1;
         }
      }
      
      public function isPathFinding() : Boolean
      {
         if(this.objectId != API.player.objectId)
         {
            return false;
         }
         return (controller as KeyController).nowPathFinding;
      }
      
      public function set sampler(param1:Sampler) : void
      {
         this._sampler = param1;
         if(this._sampler)
         {
            this._sampler.character = this;
         }
      }
      
      public function get shenqiId() : int
      {
         return this._shenqiId;
      }
      
      public function set rushing(param1:Boolean) : void
      {
         this._rushing = param1;
      }
      
      public function get player_nowPathFinding() : Boolean
      {
         return (controller as KeyController).nowPathFinding;
      }
      
      override public function checkMemory() : Boolean
      {
         return _dataProtector.checkMemory() && (this.x <= super.x + 2 && this.x >= super.x - 2) && (this.y <= super.y + 2 && this.y >= super.y - 2);
      }
      
      protected function onSwfLoaded() : void
      {
         if(this._bellNum)
         {
            this._bellNum.y = -this._crtCharHeight - 5;
         }
      }
      
      public function setWalkPathFindParam(param1:int, param2:int) : void
      {
         if(this.keyController.pathFindStateEnable)
         {
            this.keyController.stopPathFind();
            this.keyController.movingToMap = true;
            this.keyController.movingtoMapId = param2;
            if(param1 != 0)
            {
               this.keyController.movingtoLife = true;
               this.keyController.movingtoLifeId = param1;
            }
            else
            {
               this.keyController.movingtoLife = false;
               this.keyController.movingtoLifeId = 0;
            }
         }
      }
      
      public function get nowInLadderToPathFind() : Boolean
      {
         return this.keyController.nowInLadderToPathFind;
      }
      
      public function removeSkillEffect(param1:int) : void
      {
         if(Boolean(this.skillEffectDic_) && Boolean(this.skillEffectDic_[param1]))
         {
            removeChild(this.skillEffectDic_[param1]);
            delete this.skillEffectDic_[param1];
         }
      }
      
      public function setBellNumber(param1:int) : void
      {
         if(param1 < 1)
         {
            if(this._bellNum)
            {
               removeChild(this._bellNum);
               this._bellNum = null;
            }
         }
         else
         {
            if(this._bellNum)
            {
               removeChild(this._bellNum);
               this._bellNum = null;
            }
            this._bellNum = API.characterHandler.getColorNumMai(param1);
            addChild(this._bellNum);
            this.adjustLayer();
            this._bellNum.y = -this._crtCharHeight - 5;
         }
      }
      
      private function getpaihangTipY() : int
      {
         return -120;
      }
      
      private function get charTouchUpRect() : Rectangle
      {
         return this._charTouchUpRect;
      }
      
      public function player_addAttriChangeTip(param1:String, param2:int, param3:Boolean, param4:int = 0, param5:uint = 16776960, param6:Boolean = false) : void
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
         }
         if(param2 == 0 && param1 == "")
         {
            param5 = 65280;
         }
         if(this._aryAttriChangeTips == null)
         {
            this._aryAttriChangeTips = new Array();
         }
         this._aryAttriChangeTips.push({
            "tip":param1,
            "num":param2,
            "add":param3,
            "color":param5,
            "noAdd":param6
         });
         while(this._aryAttriChangeTips.length > 50)
         {
            this._aryAttriChangeTips.shift();
         }
      }
      
      public function stopPathFindInMap() : void
      {
         if(this.keyController)
         {
            this.keyController.stopPathFindInMap();
         }
      }
      
      override public function setStance(param1:Number) : void
      {
         stance = param1;
         if(stance == -1)
         {
            this.setMovementAction(MovementAction.STAND,false);
         }
         else
         {
            setAction(param1,true,false);
         }
      }
      
      public function get banghuiPaneName() : String
      {
         return this._banghuiPane.text;
      }
      
      public function getHpPercentage() : int
      {
         if(this._barMaxHp <= 0)
         {
            return 100;
         }
         if(this._barHp <= 0)
         {
            return 0;
         }
         return Math.min(100,int(this._barHp / this._barMaxHp * 100));
      }
      
      protected function onClickCharacter(param1:MouseEvent) : void
      {
         this.clickHandle();
      }
      
      override public function get outerBodyRect() : Rectangle
      {
         if(this._bodyRect == null)
         {
            this._outerBodyRect = null;
         }
         else
         {
            GeomUtil.copyRectangle(this._outerBodyRect,this._bodyRect,direction == Direction.RIGHT);
            this._outerBodyRect.offset(this.x,this.y);
         }
         return this._outerBodyRect;
      }
      
      public function setLianzhanEffect(param1:int) : void
      {
         var _loc2_:String = null;
         this.destroyLianZhanAura();
         if(param1 > 0)
         {
            _loc2_ = "Effect_LianZhanGuanHuan_" + param1;
            this._lianZhanEffect = new AuraLayerItem(_loc2_);
            this._lianZhanEffect.autoTick = false;
            this._lianZhanEffect.fps = 40;
            this._lianZhanEffect.scaleX = 139.6 / 109.5;
            this._lianZhanEffect.scaleY = 33 / 109.5;
            this._lianZhanEffect.mouseEnabled = this._lianZhanEffect.mouseChildren = false;
            this.layerAura();
         }
      }
      
      public function setHpBarValue(param1:int, param2:int) : void
      {
         this._barHp = param1;
         this._barMaxHp = param2;
         if(this._hpBar)
         {
            this._hpBar.setHp(this._barHp,this._barMaxHp);
         }
      }
      
      private function insidePositionStatusIconPane() : void
      {
         var _loc6_:MovieClip = null;
         var _loc1_:Array = [this._banghuiFlgStyle,this._skillJingJieClip,this._xieLunYanClip];
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_.length)
         {
            _loc6_ = _loc1_[_loc3_];
            if(Boolean(_loc6_) && this._statusIconPane.contains(_loc6_))
            {
               this._statusIconPane.setChildIndex(_loc6_,_loc2_);
               _loc2_++;
            }
            _loc3_++;
         }
         var _loc4_:int = this._statusIconPane.numChildren;
         if(_loc4_ == 0)
         {
            return;
         }
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            this._statusIconPane.getChildAt(_loc5_).x = 20 * _loc5_;
            _loc5_++;
         }
         this._statusIconPane.x = -10 * _loc4_;
      }
      
      public function get player_nowDoubleHealing() : Boolean
      {
         return this.healPartnerId != 0 && movementAction == MovementAction.SIT1;
      }
      
      public function player_moveToPortal(param1:Portal) : void
      {
         if(param1.pt == 10)
         {
            this.keyController.moveToInternalPortal(param1);
            return;
         }
         this.pathFind(param1.x,param1.y - 5);
         this.keyController.portalTo = param1;
      }
      
      public function get characterAnimation() : CharacterSprite
      {
         return animation as CharacterSprite;
      }
      
      public function initCombo() : void
      {
         this.keyController.initComboRun();
      }
      
      public function checkDie(param1:int) : void
      {
         if(param1 > 0)
         {
            if(isDie == true)
            {
               this.setMovementAction(MovementAction.STAND,true,false);
               setVelocity({"x":0});
            }
            isDie = false;
         }
         else
         {
            this.stopPathFind();
            isDie = true;
            if(this.isPlayer)
            {
               if(!API.dataCenter.nowEquipShiZhuang)
               {
                  API.soundPlayer.play(SoundConstants.GetDeadSound(API.dataCenter.playerJob));
               }
               API.targetHandler.curTarget = null;
               API.targetHandler.viewTarget = null;
               API.targetHandler.petTarget = null;
               API.pvpHandler.clearEnemy();
               API.targetHandler.cancelCapture();
               API.dropItemHandler.stopCaptureSword();
               API.dropItemHandler.resetCurItemGotoPickup();
            }
            if(movementAction == MovementAction.ROPE || movementAction == MovementAction.LADDER)
            {
               grounded = false;
               climbing = false;
            }
            this.setMovementAction(MovementAction.DIE,true,false);
            setVelocity({"x":0});
         }
      }
      
      override public function tickAnimation(param1:int) : void
      {
         var _loc2_:FrameQueueAnimation = null;
         if(pause)
         {
            return;
         }
         super.tickAnimation(param1);
         this.tickHealAnimation(param1);
         tickStance(param1);
         this.tickHitAndDie(param1);
         this.tickAfterimage(param1);
         if(this._maiCountEffect)
         {
            this._maiCountEffect.tick(param1);
         }
         for each(_loc2_ in this.skillEffectDic_)
         {
            _loc2_.tick(param1);
         }
      }
      
      public function addCharStatus(param1:MovieClip) : void
      {
         param1.mouseChildren = param1.mouseEnabled = false;
         if(!this._statusIconPane.contains(param1))
         {
            this._statusIconPane.addChild(param1);
         }
         this.insidePositionStatusIconPane();
      }
      
      private function onFinishTipUpTween(param1:Sprite) : void
      {
         TweenLite.to(param1,TIME_ATTRI_CHANGE_TIP * 3 / 1000,{
            "y":-this._crtCharHeight - 30 + 12,
            "alpha":0.2,
            "onComplete":this.onFinishTipDownTween,
            "onCompleteParams":[param1]
         });
      }
      
      public function checkTip() : void
      {
         var _loc1_:MapTip = null;
         this.hitTip = null;
         for each(_loc1_ in mapData.tips)
         {
            if(_loc1_.type == MapTip.TYPE_CHAR && _loc1_.rect.intersects(this.outerBodyRect))
            {
               this.hitTip = _loc1_;
               break;
            }
         }
         API.mapTipHandler.hitTip = this.hitTip;
      }
      
      public function set namestuffix(param1:String) : void
      {
         this._namestuffix = param1;
      }
      
      override public function get y() : Number
      {
         return this.isPlayer ? _dataProtector.readNumber(8) : super.y;
      }
      
      public function addShenQiAura(param1:String) : void
      {
         if(this._shenqiEffect)
         {
            return;
         }
         var _loc2_:String = param1;
         this._shenqiEffect = new AuraLayerItem(_loc2_);
         this._shenqiEffect.autoTick = false;
         this._shenqiEffect.fps = 40;
         this._shenqiEffect.mouseEnabled = this._shenqiEffect.mouseChildren = false;
         if(_loc2_ == "Effect_BossGuanHuan")
         {
            this._shenqiEffect.alpha = 0.7;
            this._shenqiEffect.scaleX = -168 / 76;
            this._shenqiEffect.scaleY = 40 / 76;
         }
         else
         {
            this._shenqiEffect.scaleX = -224 / 180;
            this._shenqiEffect.scaleY = 95 / 181.6;
         }
         this.layerAura();
         this.updateCharState();
      }
      
      private function tickCopyClock(param1:int) : void
      {
         var _loc2_:int = 0;
         if(this._nowCopyEnterClock)
         {
            this._copyEnterTimerLeft -= param1;
            if(this._copyEnterTimerLeft > 0)
            {
               _loc2_ = Math.ceil(this._copyEnterTimerLeft * 1 / 1000);
               if(this._nowCopyTimeshow != _loc2_)
               {
                  this._nowCopyTimeshow = _loc2_;
                  this.player_addAttriChangeTip(this._copyText,_loc2_,true,0,65280,true);
               }
            }
            else
            {
               this._nowCopyEnterClock = false;
               this._copyEnterTimerLeft = -1;
               this._nowCopyTimeshow = -1;
            }
         }
      }
      
      override public function get x() : Number
      {
         return this.isPlayer ? _dataProtector.readNumber(7) : super.x;
      }
      
      protected function layerAura() : void
      {
         if(currFoothold)
         {
            if(this._shenqiEffect)
            {
               ALayerManager.getInstance().getALayer(currFoothold.index1).addChild(this._shenqiEffect);
            }
            if(this._lianZhanEffect)
            {
               ALayerManager.getInstance().getALayer(currFoothold.index1).addChild(this._lianZhanEffect);
            }
            if(this._bellEffect)
            {
               ALayerManager.getInstance().getALayer(currFoothold.index1).addChild(this._bellEffect);
            }
         }
         else if(oldFoothold == null && _foothodY == int.MIN_VALUE)
         {
            if(this._shenqiEffect)
            {
               ALayerManager.getInstance().getALayer(7).addChild(this._shenqiEffect);
            }
            if(this._bellEffect)
            {
               ALayerManager.getInstance().getALayer(7).addChild(this._bellEffect);
            }
            if(this._lianZhanEffect)
            {
               ALayerManager.getInstance().getALayer(7).addChild(this._lianZhanEffect);
            }
         }
      }
      
      public function setMaiExploedCount(param1:int, param2:int) : void
      {
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         if(param1 == 0)
         {
            _loc3_ = param2;
         }
         else if(param1 == 1)
         {
            if(param2 == 0)
            {
               _loc3_ = 8 + param2;
            }
            else
            {
               _loc3_ = 16 + param2;
            }
         }
         else if(param1 == 2)
         {
            if(param2 == 0)
            {
               _loc3_ = 16 + param2;
            }
            else
            {
               _loc3_ = 8 + param2;
            }
         }
         else if(param1 == 3)
         {
            if(param2 == 0)
            {
               _loc3_ = 16 + param2;
            }
            else
            {
               _loc3_ = 24 + param2;
            }
         }
         else if(param1 == 4)
         {
            if(param2 == 0)
            {
               _loc3_ = 32 + param2;
            }
            else
            {
               _loc3_ = 32 + param2;
            }
         }
         _loc3_ = Math.min(40,Math.max(_loc3_,0));
         if(this._maiCountEffect != null)
         {
            removeChild(this._maiCountEffect);
            this._maiCountEffect = null;
         }
         if(_loc3_ > 0)
         {
            this._maiCountEffect = new FrameQueueAnimation();
            _loc4_ = ImgUtil.getImg(ImgType.Etc,"effects");
            this._maiCountEffect.data = ObjectAccessor.getFromObject(_loc4_,"maiTong" + _loc3_);
            addChild(this._maiCountEffect);
            this._maiCountEffect.mouseEnabled = this._maiCountEffect.mouseChildren = false;
            this.adjustLayer();
         }
      }
      
      public function updateMuYeZhanTitle() : void
      {
         this.removeMuYeZhanTitle();
         if(this._muYeZhanTitlePane == null)
         {
            this._muYeZhanTitlePane = new UISwfMovieClipAgent("UISwf_MuYeBattleChengHao_MYZZ",true).mcIgnoreLoading;
            addChild(this._muYeZhanTitlePane);
            this._muYeZhanTitlePane.mouseChildren = this._muYeZhanTitlePane.mouseEnabled = false;
            this.adjustLayer();
            this.doTitleLayer();
         }
      }
      
      public function get namePrifix() : String
      {
         return this._namePrifix;
      }
      
      public function destroyAura() : void
      {
         this.destroyLianZhanAura();
         this.destroyShenQiAura();
      }
      
      public function destroyShenQiAura() : void
      {
         if(Boolean(this._shenqiEffect) && this._shenqiEffect.inLayerNow)
         {
            ALayerManager.getInstance().removeChild(this._shenqiEffect);
         }
         this._shenqiEffect = null;
      }
      
      public function setCharState(param1:int) : void
      {
         this._showStatInSmallMap = param1;
      }
      
      public function removeCharStatus(param1:MovieClip) : void
      {
         if(this._statusIconPane.contains(param1))
         {
            this._statusIconPane.removeChild(param1);
         }
         this.insidePositionStatusIconPane();
      }
      
      public function resetFoothold() : void
      {
         var _loc1_:MapDataHelper = API.map.data.helper;
         var _loc2_:Foothold = _loc1_.getFootholdBelow(new Point(this.x,this.y - 20));
         this.setFoothold(_loc2_,_loc2_.getPointByX(this.x));
      }
      
      public function reland() : void
      {
         this.landed = this.grounded = false;
         this.currFoothold = null;
         this.setVelocity({
            "x":0,
            "y":10
         });
         this.setMovementAction(MovementAction.JUMP);
         this.y -= 20;
      }
      
      protected function tickAura(param1:int) : void
      {
         if(this._lianZhanEffect)
         {
            if(currFoothold == null || isDarkSight || Boolean(API.map.nowInMuVsXiao))
            {
               this._lianZhanEffect.alpha = 0;
            }
            else
            {
               this._lianZhanEffect.alpha = 1;
            }
            if(this._lianZhanEffect.visible && this._lianZhanEffect.alpha > 0)
            {
               this._lianZhanEffect.x = this.x;
               this._lianZhanEffect.y = this.y;
               this._lianZhanEffect.tick(param1);
            }
         }
         if(this._shenqiEffect)
         {
            if(currFoothold == null || isDarkSight || Boolean(API.map.nowInMuVsXiao))
            {
               this._shenqiEffect.alpha = 0;
            }
            else
            {
               this._shenqiEffect.alpha = 1;
            }
            if(this._shenqiEffect.visible && this._shenqiEffect.alpha > 0)
            {
               this._shenqiEffect.x = this.x;
               this._shenqiEffect.y = this.y;
               this._shenqiEffect.tick(param1);
            }
         }
         if(this._bellEffect)
         {
            if(currFoothold == null || isDarkSight)
            {
               this._bellEffect.alpha = 0;
            }
            else
            {
               this._bellEffect.alpha = 1;
            }
            if(this._bellEffect.visible && this._bellEffect.alpha > 0)
            {
               this._bellEffect.x = this.x;
               this._bellEffect.y = this.y;
               this._bellEffect.tick(param1);
            }
         }
      }
      
      public function get bodyRect() : Rectangle
      {
         return this._bodyRect;
      }
      
      public function removeMuYeZhanTitle() : void
      {
         if(Boolean(this._muYeZhanTitlePane) && Boolean(this._muYeZhanTitlePane.parent))
         {
            this._muYeZhanTitlePane.parent.removeChild(this._muYeZhanTitlePane);
            this._muYeZhanTitlePane = null;
            this.doTitleLayer();
         }
      }
      
      public function get shenqiColor() : uint
      {
         if(!this.hasHadShenQiList)
         {
            return 0;
         }
         switch(this.shenqiId)
         {
            case 17100001:
               return 16777215;
            case 17200001:
               return 6684927;
            case 17200002:
               return 65280;
            case 17200003:
               return 255;
            case 17200004:
               return 16776960;
            default:
               return 0;
         }
      }
      
      public function isDead() : Boolean
      {
         return movementAction == MovementAction.DIE;
      }
      
      public function setNameChengHao(param1:String, param2:uint) : void
      {
         this._namePane.setTitle(param1,param2);
      }
      
      public function getNextAttackAction() : int
      {
         return Action.attack;
      }
      
      public function updatePaiHangTitle(param1:Array) : void
      {
         if(param1 == null || param1.length == 0)
         {
            if(Boolean(this._paihangTipPane) && Boolean(this._paihangTipPane.parent))
            {
               removeChild(this._paihangTipPane);
            }
         }
         else
         {
            if(this._paihangTipPane == null)
            {
               this._paihangTipPane = new PaiHangTipPane();
            }
            addChild(this._paihangTipPane);
            this.adjustLayer();
            this.doTitleLayer();
            this._paihangTipPane.update(param1);
         }
      }
      
      private function showFristAttriChangeTip() : void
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
               _loc2_.text = _loc1_.tip + "  " + (_loc1_.noAdd ? "" : (_loc1_.add ? "+" : "-")) + " " + _loc1_.num;
            }
            else
            {
               _loc2_.text = _loc1_.tip;
            }
            if(_loc1_.num == 0 && _loc1_.tip == "")
            {
               if(this.objectId == API.player.objectId)
               {
                  if(this.movementAction == MovementAction.JUMP)
                  {
                     _loc2_.text = CNCore.FIGHT_AVD_JUMP;
                  }
                  else
                  {
                     _loc2_.text = CNCore.FIGHT_AVD;
                  }
               }
               else
               {
                  _loc2_.text = CNCore.FIGHT_MISS;
               }
            }
            _loc2_.filters = [new GlowFilter(0,0.6)];
            _loc4_ = new Sprite();
            _loc4_.addChild(_loc2_);
            _loc2_.x = -_loc2_.textWidth / 2;
            _loc2_.y = -_loc2_.textHeight / 2;
            if(this.sptfShow == null)
            {
               this.sptfShow = new Sprite();
               addChild(this.sptfShow);
               this.adjustLayer();
            }
            this.sptfShow.addChild(_loc4_);
            _loc4_.y = -this._crtCharHeight + 12;
            _loc4_.alpha = 0.2;
            if(_loc1_.num == 0 && _loc1_.tip == "")
            {
               TweenLite.to(_loc4_,TIME_ATTRI_CHANGE_TIP * 3 / 1000,{
                  "x":-160,
                  "alpha":1,
                  "onComplete":this.onFinishTipLeftTween,
                  "onCompleteParams":[_loc4_]
               });
            }
            else
            {
               TweenLite.to(_loc4_,TIME_ATTRI_CHANGE_TIP * 3 / 1000,{
                  "y":-this._crtCharHeight - 80 + 12,
                  "alpha":1,
                  "onComplete":this.onFinishTipUpTween,
                  "onCompleteParams":[_loc4_]
               });
            }
         }
      }
      
      public function getDefaultAttackRect() : Rectangle
      {
         var _loc1_:Rectangle = new Rectangle();
         _loc1_.left = -50;
         _loc1_.right = 0;
         _loc1_.top = -50;
         _loc1_.bottom = 0;
         return _loc1_;
      }
      
      private function onFinishTipLeftTween(param1:Sprite) : void
      {
         TweenLite.to(param1,TIME_ATTRI_CHANGE_TIP * 3 / 1000,{
            "x":-30,
            "alpha":0.2,
            "onComplete":this.onFinishTipDownTween,
            "onCompleteParams":[param1]
         });
      }
      
      private function doTitleLayer() : void
      {
         if(this._huSongLevelIcon)
         {
            this._huSongLevelIcon.y = -120;
            if(this._muYeZhanTitlePane)
            {
               this._muYeZhanTitlePane.y = -150;
               if(this._paihangTipPane)
               {
                  this._paihangTipPane.y = -180;
               }
            }
            else if(this._paihangTipPane)
            {
               this._paihangTipPane.y = -150;
            }
            return;
         }
         if(this._muYeZhanTitlePane)
         {
            this._muYeZhanTitlePane.y = -120;
            if(this._paihangTipPane)
            {
               this._paihangTipPane.y = -150;
            }
            return;
         }
         if(this._paihangTipPane)
         {
            this._paihangTipPane.y = -120;
            return;
         }
      }
      
      public function addBellAura(param1:String) : void
      {
         if(this._bellEffect)
         {
            return;
         }
         var _loc2_:String = param1;
         this._bellEffect = new AuraLayerItem(_loc2_);
         this._bellEffect.autoTick = false;
         this._bellEffect.fps = 40;
         this._bellEffect.mouseEnabled = this._bellEffect.mouseChildren = false;
         this._bellEffect.scaleX = -224 / 180;
         this._bellEffect.scaleY = 95 / 181.6;
         this.layerAura();
         this.updateCharState();
      }
      
      private function stopAliveCountDown() : void
      {
         if(this._nowAliveCountingDown)
         {
            this._nowAliveCountingDown = false;
            this.aliveCountDownTimeLeft = 0;
            this.nowAliveCountDownNum = 0;
         }
      }
      
      override protected function tikcLayer(param1:int) : void
      {
         if(Boolean(this._lianZhanEffect) || Boolean(this._shenqiEffect) || Boolean(this._bellEffect))
         {
            this.layerAura();
         }
         super.tikcLayer(param1);
      }
      
      override public function setMovementAction(param1:int, param2:Boolean = true, param3:Boolean = true) : void
      {
         var _loc4_:int = movementAction;
         _dataProtector.writeIndex(6,param1);
         var _loc5_:int = this.movementAction2Action(movementAction);
         if(_loc5_ != -1)
         {
            this.setAction(_loc5_,param2,param3);
         }
         if(param2 && _loc4_ != param1)
         {
            invalidate(Invalidation.MOVEMENT_ACTION);
         }
         if(_loc4_ != param1 && _loc4_ == MovementAction.SIT1)
         {
            if(this.prePosionBeforeDoubleHeal)
            {
               setPosition(this.prePosionBeforeDoubleHeal);
            }
         }
      }
      
      public function setAnimationVisible(param1:Boolean) : void
      {
         var _loc3_:FrameQueueAnimation = null;
         var _loc4_:int = 0;
         var _loc5_:DisplayObject = null;
         var _loc2_:Array = [this._shenqiEffect,this._bellEffect,this._lianZhanEffect,animation,this._maiCountEffect,this.healQueueAnimation,this._paihangTipPane,this._hpBar,MobMouseOverEffectSkin,this.sptfShow,this._maiNum,this.charSpeakPane,debuffIconLayer];
         for each(_loc3_ in this.skillEffectDic_)
         {
            _loc2_.push(_loc3_);
         }
         _loc4_ = 0;
         while(_loc4_ < _loc2_.length)
         {
            _loc5_ = _loc2_[_loc4_];
            if(_loc5_ != null)
            {
               _loc5_.visible = param1;
            }
            _loc4_++;
         }
      }
      
      override public function get aLayerType() : int
      {
         return this.isPlayer ? ALayerType.RANKPLAYER : ALayerType.RANKCHAR;
      }
      
      public function setBangHuiFlagStyle(param1:int, param2:String) : void
      {
         var _loc3_:MovieClip = null;
         this.updateBangHuiName(param2);
         if(this._banghuiFlgStyle)
         {
            this.removeCharStatus(this._banghuiFlgStyle);
            this._banghuiFlgStyle = null;
         }
         if(param1 > 0)
         {
            _loc3_ = PicTool.getJiaHuiPic(param1);
            this._banghuiFlgStyle = new MovieClip();
            this._banghuiFlgStyle.addChild(InstanceManager.createInstance("Effect_CharStatus_Kuang") as MovieClip);
            this._banghuiFlgStyle.addChild(_loc3_);
            this._banghuiFlgStyle.mouseEnabled = this._banghuiFlgStyle.mouseChildren = false;
            _loc3_.x = _loc3_.y = 1;
            _loc3_.scaleX = _loc3_.scaleY = 18 / 34;
            this.addCharStatus(this._banghuiFlgStyle);
         }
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
               MobMouseOverEffectSkin.y = -this._crtCharHeight - 8;
               addChild(MobMouseOverEffectSkin);
               this.adjustLayer();
            }
         }
      }
      
      public function get nameMain() : String
      {
         return this._nameMain;
      }
      
      private function positionNameChangeHaoStatucIcon() : void
      {
         this._namePane.y = this._namePane.paneHeight - 3;
         this._namePane.y = Math.floor(this._namePane.y);
         this._banghuiPane.y = this._namePane.y + this._banghuiPane.paneHeight - 6;
         this._banghuiPane.y = Math.floor(this._banghuiPane.y);
         if(this._banghuiPane.text != "")
         {
            this._chenghaoPane.y = this._banghuiPane.y + this._chenghaoPane.paneHeight - 6;
         }
         else
         {
            this._chenghaoPane.y = this._namePane.y + this._chenghaoPane.paneHeight - 6;
         }
         this._chenghaoPane.y = Math.floor(this._chenghaoPane.y);
         if(this._chenghaoPane.text == "")
         {
            if(this._banghuiPane.text == "")
            {
               this._statusIconPane.y = this._namePane.y;
            }
            else
            {
               this._statusIconPane.y = this._banghuiPane.y;
            }
         }
         else if(this._banghuiPane)
         {
            this._statusIconPane.y = this._chenghaoPane.y;
         }
         this._statusIconPane.y = Math.floor(this._statusIconPane.y);
      }
      
      public function showHpBar(param1:Boolean) : void
      {
         if(param1)
         {
            if(!this._nowShowHpBar)
            {
               this._nowShowHpBar = true;
               if(null == this._hpBar)
               {
                  this._hpBar = new CommonHpBar();
                  this._hpBar.setHp(this._barHp,this._barMaxHp);
                  this._hpBar.x = 0 - CommonHpBar.BAR_WIDTH / 2;
                  this._hpBar.y = 0 - this._crtCharHeight - CommonHpBar.BAR_HEIGHT - 2;
               }
               addChild(this._hpBar);
               this.adjustLayer();
               this.timer.stop();
               this.timer.start();
               this.timer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.hideHpBar);
               this.timer.addEventListener(TimerEvent.TIMER_COMPLETE,this.hideHpBar);
            }
         }
         else if(this._nowShowHpBar)
         {
            this._nowShowHpBar = false;
            if(contains(this._hpBar))
            {
               removeChild(this._hpBar);
            }
         }
      }
      
      override public function set x(param1:Number) : void
      {
         if(this.isPlayer)
         {
            _dataProtector.writeNumber(7,param1);
         }
         super.x = param1;
         if(this._nowShowSpeakPane && Boolean(this.charSpeakPane))
         {
            this.charSpeakPane.x = this.x;
         }
      }
      
      public function set namePrifix(param1:String) : void
      {
         this._namePrifix = param1;
      }
      
      public function get showStatInSmallMap() : int
      {
         return this._showStatInSmallMap;
      }
      
      public function get healPartnerId() : int
      {
         return this._healPartnerId;
      }
      
      public function setNpcPathFindParam(param1:int, param2:int) : void
      {
         if(this.keyController.pathFindStateEnable)
         {
            this.keyController.stopPathFind();
            this.keyController.movingToMap = false;
            this.keyController.movingtoLife = true;
            this.keyController.movingtoMapId = param2;
            this.keyController.movingtoLifeId = param1;
            setVelocity({
               "x":0,
               "y":int
            });
            movementAction = MovementAction.STAND;
         }
      }
      
      public function removeHuSongIcon() : void
      {
         this.showHuSongIcon = false;
         if(Boolean(this._huSongLevelIcon) && Boolean(this._huSongLevelIcon.parent))
         {
            this._huSongLevelIcon.parent.removeChild(this._huSongLevelIcon);
            this._huSongLevelIcon = null;
            this.doTitleLayer();
         }
      }
      
      private function onFinishTipDownTween(param1:Sprite) : void
      {
         this.sptfShow.removeChild(param1);
         param1 = null;
      }
      
      override public function set y(param1:Number) : void
      {
         if(this.isPlayer)
         {
            _dataProtector.writeNumber(8,param1);
         }
         super.y = param1;
         if(this._nowShowSpeakPane && Boolean(this.charSpeakPane))
         {
            this.charSpeakPane.y = this.y - this._crtCharHeight - 2;
         }
      }
      
      private function adjustLayer() : void
      {
         var _loc4_:DisplayObject = null;
         var _loc1_:int = 0;
         var _loc2_:Array = [animation,this._maiCountEffect,this.healQueueAnimation,this._namePane,this._banghuiPane,this._chenghaoPane,this._statusIconPane,this._paihangTipPane,this._muYeZhanTitlePane,this._huSongLevelIcon,this._hpBar,MobMouseOverEffectSkin,this.sptfShow,this._maiNum,this.charSpeakPane,debuffIconLayer];
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = _loc2_[_loc3_];
            if(_loc4_ != null && contains(_loc4_))
            {
               setChildIndex(_loc4_,_loc1_);
               _loc1_++;
            }
            _loc3_++;
         }
      }
      
      public function get charinfo() : SpawnPlayerInfo
      {
         return this._charinfo;
      }
      
      public function isGPathFinding() : Boolean
      {
         return this.nowInLadderToPathFind || this.isPathFinding();
      }
      
      public function resetNameColor() : void
      {
         this._namePane.setTextColor(this._namePane.getTextColor());
      }
      
      public function get weaponInfo() : WeaponInfo
      {
         if(this.characterAnimation.weapon == -1)
         {
            return null;
         }
         return WeaponInfo.getWeaponInfo(this.characterAnimation.weapon);
      }
      
      public function hideChenghao() : void
      {
         this._chenghaoPane.text = "";
         this.positionNameChangeHaoStatucIcon();
      }
      
      public function stopDoubleHeal() : void
      {
         if(this.healPartnerId != 0 && movementAction == MovementAction.SIT1)
         {
            API.healHandler.requestHealStop();
            this.healPartnerId = 0;
            this.reland();
            this.healMain = false;
         }
      }
      
      public function showIcon(param1:Sprite) : void
      {
         this._namePane.icon = param1;
         this._namePane.y = this._namePane.paneHeight - 3;
      }
      
      public function isProtectedInPeaceMap() : Boolean
      {
         return !this.isFlagFighting;
      }
      
      public function getPortrait(param1:int) : Sprite
      {
         return (animation as CharacterSprite).getPortrait(param1);
      }
      
      public function get rushing() : Boolean
      {
         return this._rushing;
      }
      
      public function destroyBellAura() : void
      {
         if(Boolean(this._bellEffect) && this._bellEffect.inLayerNow)
         {
            ALayerManager.getInstance().removeChild(this._bellEffect);
         }
         this._bellEffect = null;
         this.updateCharState();
      }
      
      override protected function checkCollision(param1:int) : void
      {
         checkInit(param1);
         checkBounds();
         checkFoothold();
         if(climbing && currLadderRope == null)
         {
            checkLadder();
         }
         if(!climbing && !this.isPlayer)
         {
            currLadderRope = null;
         }
         if(climbing && Boolean(currLadderRope))
         {
            grounded = true;
            if(!(vy > 0 && climbType == 0 && landed))
            {
               currFoothold = null;
            }
            this.x = currLadderRope.x;
         }
         if(currFoothold)
         {
            floor = currFoothold.floor;
         }
      }
      
      protected function tickAliveCountDown(param1:int) : void
      {
         var _loc2_:int = 0;
         if(this._nowAliveCountingDown)
         {
            this.aliveCountDownTimeLeft -= param1;
            if(this.aliveCountDownTimeLeft > 0)
            {
               _loc2_ = Math.ceil(this.aliveCountDownTimeLeft * 1 / 1000);
               if(this.nowAliveCountDownNum != _loc2_)
               {
                  this.nowAliveCountDownNum = _loc2_;
                  this.player_addAttriChangeTip(CNCore.FUHUO_REMAINING,this.nowAliveCountDownNum,false,0,65280,true);
               }
            }
         }
      }
      
      public function setAttachPetInfo(param1:int) : void
      {
      }
      
      public function showName() : void
      {
         this._namePane.text = this._namePrifix + this._nameMain + this._namestuffix + this._namestuffix2;
         this.positionNameChangeHaoStatucIcon();
         if(API.player.objectId == this.objectId)
         {
            API.pvpHandler.setCharNameByCrime(this.objectId,API.dataCenter.stats.crime,true);
         }
      }
      
      public function player_aliveCountDown(param1:int) : void
      {
         if(this._nowAliveCountingDown)
         {
            this.stopAliveCountDown();
         }
         this._nowAliveCountingDown = true;
         this.aliveCountDownTimeLeft = param1 * 1000;
      }
      
      public function get namestuffix() : String
      {
         return this._namestuffix;
      }
      
      public function setDirectionConfused(param1:Boolean) : void
      {
         if(!this.isPlayer)
         {
            return;
         }
         var _loc2_:Object = API.gameKey.getDirKeyCode();
         if(param1)
         {
            KeyController.CONTROL_LEFT = _loc2_.right;
            KeyController.CONTROL_RIGHT = _loc2_.left;
            KeyController.CONTROL_DOWN = _loc2_.up;
            KeyController.CONTROL_UP = _loc2_.down;
         }
         else
         {
            KeyController.CONTROL_LEFT = _loc2_.left;
            KeyController.CONTROL_RIGHT = _loc2_.right;
            KeyController.CONTROL_DOWN = _loc2_.down;
            KeyController.CONTROL_UP = _loc2_.up;
         }
      }
      
      public function get player_noTurnCamera() : Boolean
      {
         if(this.cameraTurnThisTick)
         {
            this.cameraTurnThisTick = false;
            return false;
         }
         return velocity.x == 0 && velocity.y == 0 && this.isPlayer;
      }
      
      public function stopHeal() : void
      {
         if(movementAction == MovementAction.SIT0 || movementAction == MovementAction.SIT1)
         {
            this.setMovementAction(MovementAction.STAND,true,true);
         }
      }
      
      override public function showMouseOverEffect(param1:Boolean) : void
      {
         var _loc2_:CursorManager = null;
         if(!this.isPlayer)
         {
            _loc2_ = CursorManager.getInstance();
            if(param1)
            {
               this.animation.filters = [new GlowFilter(16777215,1,6,6,5)];
            }
            else
            {
               _loc2_.hideCursor("MobMouseOverEffect_Skin");
               this.animation.filters = [];
            }
         }
      }
      
      override public function reset(param1:Object) : void
      {
         super.reset(param1);
         this._nowShowSpeakPane = this._nowShowHpBar = this._nowShowPlayerHint = this.isPlayer = false;
         this._crtTimeOut = this._timeoutPlayerHint = -1;
         this._barHp = this._barMaxHp = 0;
         this.characterAnimation.interactiveSprite.addEventListener(MouseEvent.CLICK,this.onClickCharacter);
         this.setAnimationVisible(!SysCfg.getInstance().hideCharAnimation);
         this.setNamePaneVisible(!SysCfg.getInstance().hideCharName);
         (animation as CharacterSprite).reset();
         var _loc2_:SpawnPlayerInfo = param1 as SpawnPlayerInfo;
         if(_loc2_)
         {
         }
      }
      
      public function set isFlagFighting(param1:Boolean) : void
      {
         if(this._isFlagFighting != param1)
         {
            this._isFlagFighting = param1;
            if(param1)
            {
               this._namestuffix2 = CNCore.CHAR_NAME_NO_PROTECTION_LINGYU;
            }
            else
            {
               this._namestuffix2 = "";
            }
            this.showName();
         }
      }
      
      public function setTotalSkillLevel(param1:int) : void
      {
         var _loc3_:MovieClip = null;
         if(this._skillJingJieClip)
         {
            this.removeCharStatus(this._skillJingJieClip);
            this._skillJingJieClip = null;
         }
         var _loc2_:int = SkillJingJie.getJingjie(param1);
         if(_loc2_ >= 0)
         {
            _loc3_ = PicTool.getRenShuJingJieIcon(_loc2_);
            this._skillJingJieClip = new MovieClip();
            this._skillJingJieClip.addChild(InstanceManager.createInstance("Effect_CharStatus_Kuang") as MovieClip);
            this._skillJingJieClip.addChild(_loc3_);
            this._skillJingJieClip.mouseEnabled = this._skillJingJieClip.mouseChildren = false;
            _loc3_.x = _loc3_.y = 10;
            _loc3_.scaleX = 18 / 30;
            _loc3_.scaleY = 18 / 30;
            this.addCharStatus(this._skillJingJieClip);
         }
      }
      
      public function pathFindStagePoint(param1:Point) : void
      {
         var _loc2_:Point = API.map.globalToLocal(param1);
         this.pathFind(_loc2_.x,_loc2_.y);
      }
      
      public function get characterName() : String
      {
         if(objectId == API.dataCenter.stats.id)
         {
            return API.dataCenter.stats.name;
         }
         return this._charinfo.name;
      }
      
      public function resetPositionByFoothold() : void
      {
         var _loc2_:Object = null;
         var _loc1_:Foothold = this.currFoothold;
         if(_loc1_)
         {
            if(this.x < _loc1_.x1)
            {
               this.x = _loc1_.x1;
            }
            if(this.x > _loc1_.x2)
            {
               this.x = _loc1_.x2;
            }
            _loc2_ = _loc1_.getPointByX(this.x);
            this.setPosition(_loc2_);
         }
      }
      
      public function setHuSongIcon(param1:int) : void
      {
         this.removeHuSongIcon();
         this.showHuSongIcon = true;
         if(this._huSongLevelIcon == null)
         {
            this._huSongLevelIcon = new UISwfMovieClipAgent("UISwf_HuSongIcon_Level" + param1 + "",true).mcIgnoreLoading;
            addChild(this._huSongLevelIcon);
            this._huSongLevelIcon.mouseChildren = this._huSongLevelIcon.mouseEnabled = false;
            this.adjustLayer();
            this.doTitleLayer();
         }
      }
      
      public function get touchUpRect() : Rectangle
      {
         var _loc1_:Rectangle = this.charTouchUpRect;
         var _loc2_:Rectangle = _loc1_.clone();
         _loc2_.left += _velocity.x * 100 / 1000;
         _loc2_.top += _velocity.y * 100 / 1000;
         var _loc3_:Rectangle = new Rectangle();
         _loc3_.top = Math.min(_loc1_.top,_loc2_.top);
         _loc3_.bottom = Math.max(_loc1_.bottom,_loc2_.bottom);
         _loc3_.left = Math.min(_loc1_.left,_loc2_.left);
         _loc3_.right = Math.max(_loc1_.right,_loc2_.right);
         return _loc3_;
      }
      
      public function get keyController() : KeyController
      {
         return controller as KeyController;
      }
      
      public function player_warfieldClock(param1:int) : void
      {
         this.player_stopWarfieldClock();
         this._nowWarFieldClock = true;
         this._warFieldTimerLeft = param1 * 1000;
      }
      
      public function updateChengHao(param1:String) : void
      {
         this._chenghaoPane.text = param1 || "";
         this.positionNameChangeHaoStatucIcon();
      }
      
      public function setNameColor(param1:uint) : void
      {
         this._namePane.setTextColor(param1);
      }
      
      private function stopMaiDelayExplode() : void
      {
         if(this._maiNum)
         {
            removeChild(this._maiNum);
            this._maiNum = null;
         }
         this._maiLastPt = false;
         this._maiLastTime = 0;
         this._nowMaiDelayExploding = false;
         this._nowColorNumber = -1;
      }
      
      public function player_stopWarfieldClock() : void
      {
         if(this._nowWarFieldClock)
         {
            this._nowWarFieldClock = false;
            this._warFieldTimerLeft = -1;
            this._nowWarFieldTimeshow = -1;
         }
      }
      
      public function pathFind(param1:Number, param2:Number, param3:int = 0, param4:Boolean = false) : int
      {
         if(this.keyController.pathFindStateEnable)
         {
            this.keyController.stopPathFind();
            return this.keyController.pathFind(param1,param2,param3,true,param4);
         }
         if(isDie)
         {
            API.ui.addNotice(CNCore.PATH_NO_DEAD);
         }
         return 0;
      }
      
      protected function tickHitAndDie(param1:int) : void
      {
         if(this.isHit && !isDie)
         {
            animation.luminous = true;
            this._hitPastTime += param1;
            if(this._hitPastTime > this._hitCoolTime)
            {
               this.isHit = false;
               animation.luminous = false;
               this._hitPastTime = 0;
            }
         }
      }
      
      override public function set isDarkSight(param1:Boolean) : void
      {
         super.isDarkSight = param1;
         if(this.objectId == API.player.objectId)
         {
            if(param1)
            {
               animation.alpha = 0.5;
            }
            else
            {
               animation.alpha = 1;
            }
         }
         else
         {
            this.visible = !param1;
         }
      }
      
      public function removeAllPane() : void
      {
         if(this._nowShowSpeakPane && API.overheadLayer)
         {
            API.overheadLayer.removeChild(this.charSpeakPane);
         }
         this.destroyAura();
         this.characterAnimation.interactiveSprite.removeEventListener(MouseEvent.CLICK,this.onClickCharacter);
      }
      
      private function findTransformCardItemId() : int
      {
         var _loc1_:* = null;
         var _loc2_:int = 0;
         if(this.isPlayer)
         {
            _loc1_ = DataCenter.getInstance().equippedItems;
            if(_loc1_)
            {
               _loc2_ = 0;
               while(_loc2_ < _loc1_.length)
               {
                  if(_loc1_[_loc2_].position == EquipmentPosition.EquipSZ)
                  {
                     this._charinfo = this._charinfo ? this._charinfo : new SpawnPlayerInfo();
                     this._charinfo.itemEffect = _loc1_[_loc2_].afterimageFlag > 0 ? 1 : 0;
                     return _loc1_[_loc2_].itemId;
                  }
                  _loc2_++;
               }
            }
         }
         else if(this._charinfo && this._charinfo.look && this._charinfo.look.myEquipments)
         {
            var _loc3_:Array = this._charinfo.look.myEquipments;
            _loc2_ = 0;
            while(_loc2_ < _loc3_.length)
            {
               if(_loc3_[_loc2_].position == EquipmentPosition.EquipSZ)
               {
                  return _loc3_[_loc2_].itemId;
               }
               _loc2_++;
            }
         }
         return -1;
      }
      
      private function checkAfterimageConfig() : void
      {
         var _loc1_:int = this.findTransformCardItemId();
         if(_loc1_ <= 0)
         {
            if(this._afterimageEnabled)
            {
               this._afterimageEnabled = false;
               this._afterimageLastItemId = -1;
               this.clearAfterimages();
            }
            return;
         }
         var _loc2_:Object = PicTool.getItemObject(_loc1_);
         if(_loc2_ == null)
         {
            return;
         }
         this._afterimageLastItemId = _loc1_;
         var _loc4_:Boolean = false;
         if(this._charinfo && this._charinfo.itemEffect == 1)
         {
            _loc4_ = true;
         }
         if(_loc4_)
         {
            this._afterimageEnabled = true;
         }
         else
         {
            this._afterimageEnabled = false;
            this.clearAfterimages();
         }
      }
      
      protected function tickAfterimage(param1:int) : void
      {
         this._afterimageCheckTimer += param1;
         if(this._afterimageCheckTimer >= 500)
         {
            this._afterimageCheckTimer = 0;
            this.checkAfterimageConfig();
         }
         if(!this._afterimageEnabled)
         {
            return;
         }
         var _loc2_:int = movementAction;
         if(_loc2_ != MovementAction.WALK && _loc2_ != MovementAction.JUMP)
         {
            return;
         }
         this._afterimageTimer += param1;
         if(this._afterimageTimer < this._afterimageInterval)
         {
            return;
         }
         this._afterimageTimer = 0;
         var _loc3_:CharacterSprite = animation as CharacterSprite;
         var _loc4_:Object = _loc3_.getCurrentFrameSnapshot();
         if(_loc4_ == null || _loc4_.bitmapData == null)
         {
            return;
         }
         var _loc5_:BitmapData = _loc4_.bitmapData.clone();
         var _loc6_:Bitmap = new Bitmap(_loc5_);
         _loc6_.alpha = this._afterimageInitAlpha;
         _loc6_.scaleX = _loc4_.scaleX;
         if(_loc4_.scaleX < 0)
         {
            _loc6_.x = this.x - _loc4_.originX;
         }
         else
         {
            _loc6_.x = this.x + _loc4_.originX;
         }
         _loc6_.y = this.y + _loc4_.originY;
         var _loc9_:* = API.map ? API.map.effectsLayer : null;
         if(_loc9_)
         {
            _loc9_.addChild(_loc6_);
         }
         else if(this.parent)
         {
            this.parent.addChild(_loc6_);
         }
         this._afterimageList.push(_loc6_);
         TweenLite.to(_loc6_,this._afterimageDuration,{
            "alpha":0,
            "onComplete":this.onAfterimageComplete,
            "onCompleteParams":[_loc6_]
         });
         while(this._afterimageList.length > this._afterimageMax)
         {
            this.onAfterimageComplete(this._afterimageList[0]);
         }
      }
      
      private function onAfterimageComplete(param1:Bitmap) : void
      {
         TweenLite.killTweensOf(param1);
         if(param1.bitmapData)
         {
            param1.bitmapData.dispose();
         }
         var _loc2_:int = this._afterimageList.indexOf(param1);
         if(_loc2_ != -1)
         {
            this._afterimageList.splice(_loc2_,1);
         }
         if(param1.parent)
         {
            param1.parent.removeChild(param1);
         }
      }
      
      public function clearAfterimages() : void
      {
         var _loc1_:Bitmap = null;
         for each(_loc1_ in this._afterimageList)
         {
            TweenLite.killTweensOf(_loc1_);
            if(_loc1_.bitmapData)
            {
               _loc1_.bitmapData.dispose();
            }
            if(_loc1_.parent)
            {
               _loc1_.parent.removeChild(_loc1_);
            }
         }
         this._afterimageList = [];
         this._afterimageTimer = 0;
      }
      
      private function tickWarfieldClock(param1:int) : void
      {
         var _loc2_:int = 0;
         if(this._nowWarFieldClock)
         {
            this._warFieldTimerLeft -= param1;
            if(this._warFieldTimerLeft > 0)
            {
               _loc2_ = Math.ceil(this._warFieldTimerLeft * 1 / 1000);
               if(this._nowWarFieldTimeshow != _loc2_)
               {
                  this._nowWarFieldTimeshow = _loc2_;
                  this.player_addAttriChangeTip(CNCore.SHENQI_ZHANCHANG_OVER_REMAINING,_loc2_,true,0,65280,true);
               }
            }
            else
            {
               this._nowWarFieldClock = false;
               this._warFieldTimerLeft = -1;
               this._nowWarFieldTimeshow = -1;
            }
         }
      }
      
      public function destroyLianZhanAura() : void
      {
         if(Boolean(this._lianZhanEffect) && this._lianZhanEffect.inLayerNow)
         {
            ALayerManager.getInstance().removeChild(this._lianZhanEffect);
         }
         this._lianZhanEffect = null;
      }
      
      public function initialize(param1:Object) : void
      {
         var _loc2_:String = null;
         for(_loc2_ in param1)
         {
            if((this.characterAnimation as DisplayObject).hasOwnProperty(_loc2_))
            {
               this.characterAnimation[_loc2_] = param1[_loc2_];
            }
         }
      }
      
      public function copyVisibleAppearanceFrom(param1:Character) : void
      {
         if(param1 == null || param1.characterAnimation == null)
         {
            return;
         }
         var _loc2_:CharacterSprite = param1.characterAnimation.clone();
         _loc2_.setAction(Action.stand);
         _loc2_.render();
         _loc2_.play();
         if(animation && animation.parent == this)
         {
            removeChild(animation);
         }
         animation = _loc2_;
         addChildAt(animation,0);
         this._namePrifix = param1._namePrifix;
         this._nameMain = param1._nameMain;
         this._namestuffix = param1._namestuffix;
         this._namestuffix2 = param1._namestuffix2;
         this._namePane.copyVisualFrom(param1._namePane);
         this._banghuiPane.copyVisualFrom(param1._banghuiPane);
         this._chenghaoPane.copyVisualFrom(param1._chenghaoPane);
         if(param1.hasHadShenQiList)
         {
            this.updateShenQiStat([param1.shenqiId]);
         }
         else
         {
            this.updateShenQiStat([]);
         }
         this.positionNameChangeHaoStatucIcon();
      }
      
      public function resetCharView() : void
      {
         this.setNameChengHao(null,16776960);
         if(this.objectId == API.player.objectId)
         {
            this.nameMain = API.dataCenter.stats.name;
         }
         else if(this.charinfo)
         {
            this.nameMain = this.charinfo.name;
         }
         else
         {
            this.nameMain = API.dataCenter.stats.name;
         }
         this.showName();
         this.setNamePaneVisibleExNamePane(true);
      }
      
      public function updateShenQiStat(param1:Array) : void
      {
         var _loc3_:int = 0;
         var _loc2_:* = param1.length > 0;
         if(!_loc2_ && !this.hasHadShenQiList)
         {
            return;
         }
         this.destroyShenQiAura();
         this.hasHadShenQiList = false;
         if(_loc2_)
         {
            _loc3_ = Util.arrayMax(param1);
            this._shenqiId = _loc3_;
            if(_loc3_ != Number.MIN_VALUE)
            {
               this.addShenQiAura(StringTool.getShenQiAuraEffectName(_loc3_));
               this.hasHadShenQiList = true;
            }
         }
         this.updateCharState();
      }
      
      public function set bodyAttackChecker(param1:AbstractController) : void
      {
         this._bodyAttackChecker = param1;
         if(this._bodyAttackChecker)
         {
            this._bodyAttackChecker.target = this;
         }
      }
      
      override public function get headPoint() : Point
      {
         return this._headPoint;
      }
      
      protected function afterTick() : void
      {
         var _loc1_:CharacterSprite = animation as CharacterSprite;
         var _loc2_:Number = _loc1_.charHeight + 3;
         var _loc3_:Number = _loc1_.charXLeft;
         var _loc4_:Number = _loc1_.charXRight;
         if(_loc2_ != this._crtCharHeight || _loc3_ != this._crtCharXLeft || _loc4_ != this._crtCharXRight)
         {
            if(_loc2_ != this._crtCharHeight)
            {
               this._crtCharHeight = _loc2_;
               this.adjustHeights();
            }
            this._crtCharXLeft = _loc3_;
            this._crtCharXRight = _loc4_;
         }
      }
      
      public function isMovementActionAAttack() : Boolean
      {
         return movementAction == MovementAction.ATTACK;
      }
      
      public function stopPathFind() : void
      {
         this.keyController.stopPathFind();
      }
      
      override protected function movementAction2Action(param1:int) : int
      {
         return param1;
      }
      
      public function setNamePaneVisible(param1:Boolean) : void
      {
         var _loc4_:DisplayObject = null;
         var _loc2_:Array = [this._namePane,this._banghuiPane,this._chenghaoPane,this._statusIconPane,this._huSongLevelIcon];
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = _loc2_[_loc3_];
            if(_loc4_ != null)
            {
               _loc4_.visible = param1;
            }
            _loc3_++;
         }
         this.positionNameChangeHaoStatucIcon();
         if(API.map.nowInMuVsXiao)
         {
            this.nameMain = LangUtilCore.get("MuVsXiao_CharName");
            this.showName();
            this.setNamePaneVisibleExNamePane(false);
         }
         else if(this.nameMain == LangUtilCore.get("MuVsXiao_CharName"))
         {
            if(this.objectId == API.player.objectId)
            {
               this.nameMain = API.dataCenter.stats.name;
            }
            else if(this.charinfo)
            {
               this.nameMain = this.charinfo.name;
            }
            else
            {
               this.nameMain = API.dataCenter.stats.name;
            }
            this.showName();
            this.setNamePaneVisibleExNamePane(true);
         }
      }
      
      override public function globalClick() : void
      {
         if(!this.isPlayer)
         {
            this.clickHandle();
         }
      }
      
      public function get isFlagFighting() : Boolean
      {
         return this._isFlagFighting;
      }
      
      public function setCharView(param1:String) : void
      {
         if(MuYeDaZhanManager.getInstance().isInMuYeDaZhan)
         {
            this.nameMain = param1;
            this.showName();
            this.setNamePaneVisibleExNamePane(false);
         }
      }
      
      override public function tick(param1:int) : void
      {
         oldFoothold = currFoothold;
         this.oldClimbing = climbing;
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
            if(inLayerNow && this.isPlayer)
            {
               ALayerManager.getInstance().removeChild(this);
            }
         }
         var _loc3_:CharacterSprite = animation as CharacterSprite;
         if(this._lastCharHeight == 0 && Boolean(_loc3_.charHeight))
         {
            this._lastCharHeight = _loc3_.charHeight;
            this.onSwfLoaded();
         }
         this._crtCharHeight = _loc3_.charHeight + 3;
         this._crtCharXLeft = _loc3_.charXLeft;
         this._crtCharXRight = _loc3_.charXRight;
         if(this.isPlayer)
         {
            if(!API.world.maploading)
            {
               if(_controller)
               {
                  _controller.tick(param1);
               }
            }
            if(this._sampler)
            {
               this._sampler.tick(param1);
            }
         }
         else if(!this.isPlayer)
         {
            if(_controller)
            {
               _controller.tick(param1);
            }
         }
         var _loc4_:Boolean = (movementAction == MovementAction.SIT0 || movementAction == MovementAction.SIT1 || movementAction == MovementAction.STAND) && currFoothold != null;
         var _loc5_:Boolean = !this.isPlayer && _loc4_;
         if(!_loc4_)
         {
            applyGravity(param1);
         }
         if(this.isPlayer || !this.isPlayer && !_loc5_)
         {
            this.checkCollision(param1);
         }
         if(!(!this.isPlayer && (_loc2_ || SysCfg.getInstance().hideCharAnimation)))
         {
            this.tickAnimation(param1);
         }
         var _loc6_:Boolean = true;
         if(oldFoothold == currFoothold && inLayerNow)
         {
            _loc6_ = false;
         }
         if(this.oldClimbing != climbing)
         {
            _loc6_ = true;
         }
         if(_loc2_ && !this.isPlayer)
         {
            _loc6_ = false;
         }
         if(_loc6_)
         {
            this.tikcLayer(param1);
         }
         if(!_loc4_)
         {
            applyVelocity(param1);
         }
         if(!_loc4_)
         {
            checkAbyss(param1);
         }
         this.afterTick();
         if(this.isPlayer)
         {
            if(this.nowComboLeftTime > 0)
            {
               this.nowComboLeftTime -= param1;
               if(this.nowComboLeftTime <= 0)
               {
                  this.nowComboAction = null;
                  this.nowComboIndex = 0;
               }
            }
         }
         if(this.isPlayer)
         {
            if(movementAction != MovementAction.SIT1 && this.healPartnerId != 0)
            {
               this.stopDoubleHeal();
            }
         }
         if(this.timeLeftAttriChangeTip > 0)
         {
            this.timeLeftAttriChangeTip -= param1;
         }
         if(this.timeLeftAttriChangeTip <= 0 && this._aryAttriChangeTips && this._aryAttriChangeTips.length > 0)
         {
            this.showFristAttriChangeTip();
            this.timeLeftAttriChangeTip = 400;
         }
         this.tickMaiDelay(param1);
         if(this.isPlayer)
         {
            this.tickWarfieldClock(param1);
            this.tickAliveCountDown(param1);
            this.tickCopyClock(param1);
         }
         this.tickAura(param1);
      }
      
      override protected function addAnimationListener() : void
      {
         if(!this.isPlayer)
         {
            super.addAnimationListener();
         }
         else
         {
            this.mouseEnabled = false;
            this.mouseChildren = false;
         }
      }
      
      public function setXieLunYanState(param1:int) : void
      {
         if(param1 > 14)
         {
            param1 = 14;
         }
         var _loc2_:UISwfMovieClipAgent = null;
         var _loc3_:MovieClip = null;
         if(this._xieLunYanClip)
         {
            this.removeCharStatus(this._xieLunYanClip);
            this._xieLunYanClip = null;
         }
         if(param1 > 1 && param1 <= 14)
         {
            _loc2_ = new UISwfMovieClipAgent("UISwf_xielunyanState_state" + (param1 <= 6 ? param1 : (param1 <= 8 ? 6 : param1 - 2)),true);
            _loc3_ = _loc2_.mcIgnoreLoading;
            this._xieLunYanClip = new MovieClip();
            this._xieLunYanClip.addChild(InstanceManager.createInstance("Effect_CharStatus_Kuang") as MovieClip);
            this._xieLunYanClip.addChild(_loc3_);
            this._xieLunYanClip.mouseEnabled = this._xieLunYanClip.mouseChildren = false;
            _loc3_.x = _loc3_.y = 0;
            this.addCharStatus(this._xieLunYanClip);
         }
      }
      
      protected function adjustHeights() : void
      {
         if(this._nowShowSpeakPane && Boolean(this.charSpeakPane))
         {
            this.charSpeakPane.y = this.y - this._crtCharHeight - 2;
         }
         if(this._nowShowPlayerHint && Boolean(this._playerHintTip))
         {
            this._playerHintTip.y = -this._crtCharHeight - PlayerHintTip.HINT_HEIGHT;
         }
         if(this._nowShowHpBar && Boolean(this._hpBar))
         {
            this._hpBar.y = 0 - this._crtCharHeight - CommonHpBar.BAR_HEIGHT - 2;
         }
      }
      
      public function forceSamplerSend() : void
      {
         this.sampler.sampleMovement(true);
         validate();
      }
      
      public function updateBangHuiName(param1:String) : void
      {
         if(param1 == null)
         {
            param1 = "";
         }
         if(param1 != "")
         {
            this._banghuiPane.text = CNCore.CHAR_NAME_FAMILY + param1;
         }
         else
         {
            this._banghuiPane.text = "";
         }
         this.positionNameChangeHaoStatucIcon();
      }
      
      private function hideHpBar(param1:Event) : void
      {
         this.showHpBar(false);
      }
      
      public function set isGuajiProtected(param1:Boolean) : void
      {
         this._isGuajiProtected = param1;
      }
      
      public function set nameMain(param1:String) : void
      {
         this._nameMain = param1;
      }
      
      protected function clickHandle() : void
      {
         if(!this.isPlayer)
         {
            API.targetHandler.viewTarget = this;
         }
      }
      
      public function get bodyAttackChecker() : AbstractController
      {
         return this._bodyAttackChecker;
      }
      
      public function maiDelayExplode(param1:int, param2:Boolean) : void
      {
         if(this._nowMaiDelayExploding)
         {
            this.stopMaiDelayExplode();
         }
         this._nowMaiDelayExploding = true;
         this._maiLastTime = param1 * 1000;
         this._maiLastPt = param2;
      }
      
      public function endSpeak() : void
      {
         if(this._nowShowSpeakPane && this.charSpeakPane && API.overheadLayer && Boolean(API.overheadLayer.contains(this.charSpeakPane)))
         {
            API.overheadLayer.removeChild(this.charSpeakPane);
            this._nowShowSpeakPane = false;
         }
      }
      
      public function startHeal() : void
      {
         this.stopPathFind();
         this.setMovementAction(MovementAction.SIT0,true,false);
         setVelocity({
            "x":0,
            "y":0
         });
      }
      
      protected function tickHealAnimation(param1:int) : void
      {
         var _loc2_:Object = null;
         if(movementAction == MovementAction.SIT0 || movementAction == MovementAction.SIT1)
         {
            if(this.healQueueAnimation == null)
            {
               _loc2_ = ImgUtil.getImg(ImgType.Etc,"effects");
               this.healQueueAnimation = new FrameQueueAnimation();
               this.healQueueAnimation.mouseEnabled = this.healQueueAnimation.mouseChildren = false;
               this.healQueueAnimation.data = ObjectAccessor.getFromObject(_loc2_,"healNew");
            }
            if(!contains(this.healQueueAnimation))
            {
               addChild(this.healQueueAnimation);
               this.adjustLayer();
            }
            this.healQueueAnimation.tick(param1);
         }
         else if(Boolean(this.healQueueAnimation) && contains(this.healQueueAnimation))
         {
            removeChild(this.healQueueAnimation);
         }
      }
      
      public function onTouchItem(param1:int) : void
      {
         if(controller is PlayerController)
         {
            controller.onTouchItem(param1);
         }
      }
      
      public function showPlayerHint(param1:String) : void
      {
         this.endSpeak();
         if(null == this._playerHintTip)
         {
            this._playerHintTip = new PlayerHintTip();
            this._playerHintTip.container = this;
            this._playerHintTip.x = -PlayerHintTip.HINT_WIDTH / 2;
            this._playerHintTip.y = -this._crtCharHeight - PlayerHintTip.HINT_HEIGHT;
         }
         this._playerHintTip.hintStr = param1;
         this._playerHintTip.show();
         if(this._timeoutPlayerHint != -1)
         {
            clearTimeout(this._timeoutPlayerHint);
            this._timeoutPlayerHint = -1;
         }
         this._timeoutPlayerHint = setTimeout(this.hidePlayerHint,5000);
         this._nowShowPlayerHint = true;
      }
      
      override protected function createAnimation() : void
      {
         animation = new CharacterSprite(this.isPlayer);
         addChild(animation);
         animation.render();
         animation.play();
      }
      
      private function setNamePaneVisibleExNamePane(param1:Boolean) : void
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:DisplayObject = null;
         if(this._namePane.visible)
         {
            _loc2_ = [this._banghuiPane,this._chenghaoPane,this._statusIconPane,this._paihangTipPane,this._muYeZhanTitlePane];
            _loc3_ = 0;
            while(_loc3_ < _loc2_.length)
            {
               _loc4_ = _loc2_[_loc3_];
               if(_loc4_ != null)
               {
                  _loc4_.visible = param1;
               }
               _loc3_++;
            }
         }
      }
      
      public function set isPvpProtected(param1:Boolean) : void
      {
         this._isPvpProtected = param1;
         if(param1)
         {
            if(this.objectId == API.player.objectId)
            {
               this.nameMain = API.dataCenter.stats.name;
               this.namestuffix = CNCore.CHAR_NAME_PROTECTION;
            }
            else if(this.charinfo)
            {
               this.nameMain = this.charinfo.name;
               this.namestuffix = CNCore.CHAR_NAME_PROTECTION;
            }
            else
            {
               this.nameMain = API.dataCenter.stats.name;
               this.namestuffix = CNCore.CHAR_NAME_PROTECTION;
            }
         }
         else if(this.objectId == API.player.objectId)
         {
            this.namestuffix = "";
            this.nameMain = API.dataCenter.stats.name;
         }
         else if(this.charinfo)
         {
            this.namestuffix = "";
            this.nameMain = this.charinfo.name;
         }
         else
         {
            this.namestuffix = "";
            this.nameMain = API.dataCenter.stats.name;
         }
         this.showName();
      }
      
      public function get isGuajiProtected() : Boolean
      {
         return this._isGuajiProtected;
      }
      
      public function get isPvpProtected() : Boolean
      {
         return this._isPvpProtected;
      }
      
      public function canHeal() : Boolean
      {
         return [MovementAction.STAND,MovementAction.WALK].indexOf(movementAction) != -1;
      }
      
      public function hidePlayerHint() : void
      {
         if(this._timeoutPlayerHint != -1)
         {
            clearTimeout(this._timeoutPlayerHint);
            this._timeoutPlayerHint = -1;
         }
         this._nowShowPlayerHint = false;
         this._playerHintTip.hide();
      }
      
      override public function set status(param1:int) : void
      {
         var _loc2_:int = MovementStatus.getMovementAction(param1);
         if(_loc2_ == MovementAction.DIE)
         {
            this.setMovementAction(_loc2_,true,false);
         }
         else if(_loc2_ == Action.alert || _loc2_ == MovementAction.stab1 || _loc2_ == MovementAction.stab2 || _loc2_ == MovementAction.stab3)
         {
            stance = _loc2_;
            this.setMovementAction(_loc2_,true,true);
         }
         else
         {
            this.setMovementAction(_loc2_,true,true);
         }
         this.direction = MovementStatus.getDirection(param1);
      }
      
      public function set namestuffix2(param1:String) : void
      {
         this._namestuffix2 = param1;
      }
      
      public function set healPartnerId(param1:int) : void
      {
         this._healPartnerId = param1;
      }
      
      public function speakWords(param1:String) : void
      {
         if(param1 == null)
         {
            return;
         }
         if(this._nowShowPlayerHint)
         {
            return;
         }
         if(!this.charSpeakPane)
         {
            this.charSpeakPane = new ChatBalloon();
            this.charSpeakPane.skin = ChatBalloon.CHAR_0;
         }
         this._nowShowSpeakPane = true;
         if(API.overheadLayer)
         {
            API.overheadLayer.addChild(this.charSpeakPane);
         }
         this.charSpeakPane.x = this.x;
         this.charSpeakPane.y = this.y - this._crtCharHeight - 2;
         this.charSpeakPane.text = param1;
         if(this._crtTimeOut != -1)
         {
            clearTimeout(this._crtTimeOut);
            this._crtTimeOut = -1;
         }
         this._crtTimeOut = setTimeout(this.endSpeak,TIME_SPEAK);
      }
      
      public function get namestuffix2() : String
      {
         return this._namestuffix2;
      }
      
      public function resizeHandler(param1:int, param2:int) : void
      {
         (controller as KeyController).resizeHandler(param1,param2);
      }
      
      public function player_showCopyEnterClock(param1:int, param2:int, param3:Boolean = true, param4:String = "") : void
      {
         if(this._nowCopyEnterClock)
         {
            this._nowCopyEnterClock = false;
            this._copyEnterTimerLeft = -1;
            this._nowCopyTimeshow = -1;
         }
         if(param4)
         {
            this._copyText = param4;
         }
         else if(param3)
         {
            this._copyText = CNCore.FUBEN_DAOJISHI;
         }
         else
         {
            this._copyText = LangUtilCore.get("JINGJICHANG_DAOJISHI");
         }
         this._nowCopyEnterClock = true;
         this._copyEnterTimerLeft = param2 * 1000;
      }
   }
}

