package com.mxw.roles
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.language.CNCore;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.DisplayUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.CommonHpBar;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.data.enums.CocoStatType;
   import com.mxw.data.flag.MapFlagInfo;
   import com.mxw.map.data.Foothold;
   import com.mxw.roles.avatar.FlagSprite;
   import com.mxw.roles.avatar.RoleNamePane;
   import com.mxw.roles.enums.MobAction;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   import gs.TweenLite;
   
   public class Flag extends AbstractLifeObject
   {
      
      public static const COMBO_TIME:int = 1000;
      
      public static const TIME_ATTRI_CHANGE_TIP:int = 200;
      
      private var _crtHideHpBarTimeout:int = -1;
      
      private var _bangPane:RoleNamePane = null;
      
      private var timeLeftAttriChangeTip:int = 0;
      
      protected var _angroAtPlayer:Boolean = false;
      
      protected var nowComboAction:Array;
      
      private var _id:int;
      
      public var percentHp:int = 100;
      
      protected var _outerBodyRect:Rectangle = null;
      
      private var _spawnInfo:MapFlagInfo;
      
      private var _aryAttriChangeTips:Array;
      
      protected var _iconPane:Sprite;
      
      protected var nowComboIndex:int;
      
      protected var nowComboLeftTime:int;
      
      private var _namePane:RoleNamePane = null;
      
      private var _hpBar:CommonHpBar = null;
      
      public function Flag(param1:MapFlagInfo)
      {
         super();
         this._spawnInfo = param1;
         this._id = param1.flag_level;
         this.initializeLook();
         this.setIcon(param1.flag_name,param1.flag_level,param1.bangName);
      }
      
      public function die() : void
      {
         if(Boolean(API.targetHandler.curTarget) && API.targetHandler.curTarget.objectId == objectId)
         {
            API.targetHandler.curTarget = null;
         }
      }
      
      private function onFinishTipDownTween(param1:Sprite) : void
      {
         removeChild(param1);
         param1 = null;
      }
      
      public function get mAnimation() : FlagSprite
      {
         return animation as FlagSprite;
      }
      
      override public function tick(param1:int) : void
      {
         if(DisplayUtil.outOfStage(this,false))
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
            if(inLayerNow)
            {
               ALayerManager.getInstance().removeChild(this);
            }
            return;
         }
         if(!inLayerNow && currFoothold != null)
         {
            ALayerManager.getInstance().getALayer(currFoothold.index1).addChild(this);
         }
         if(!API.world.maploading)
         {
            if(_controller)
            {
               _controller.tick(param1);
            }
            tickAnimation(param1);
         }
         if(this.timeLeftAttriChangeTip > 0)
         {
            this.timeLeftAttriChangeTip -= param1;
         }
         if(Boolean(this.timeLeftAttriChangeTip <= 0) && Boolean(this._aryAttriChangeTips) && this._aryAttriChangeTips.length > 0)
         {
            this.showFristAttriChangeTip();
            this.timeLeftAttriChangeTip = TIME_ATTRI_CHANGE_TIP;
         }
      }
      
      override protected function onMouseSelect(param1:MouseEvent) : void
      {
         API.targetHandler.viewTarget = this;
      }
      
      override public function globalClick() : void
      {
         this.onMouseSelect(null);
      }
      
      public function get bodyRect() : Rectangle
      {
         return (animation as FlagSprite).bodyRect;
      }
      
      public function get angroAtPlayer() : Boolean
      {
         return this._angroAtPlayer;
      }
      
      private function hideMobHpBar() : void
      {
         if(Boolean(this._hpBar) && contains(this._hpBar))
         {
            removeChild(this._hpBar);
            this._hpBar = null;
         }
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
      
      public function get info() : MapFlagInfo
      {
         return this._spawnInfo;
      }
      
      override public function get outerBodyRect() : Rectangle
      {
         if(this._outerBodyRect == null)
         {
            this._outerBodyRect = new Rectangle(-27,-95,54,95);
            this._outerBodyRect.offset(x,y);
         }
         return this._outerBodyRect;
      }
      
      override public function showMouseOverEffect(param1:Boolean) : void
      {
         super.showMouseOverEffect(param1);
      }
      
      protected function initializeLook() : void
      {
         this.mAnimation.skin = this._id;
         this.mAnimation.setAction(MobAction.stand);
         this._namePane = new RoleNamePane(4059383);
         this._bangPane = new RoleNamePane(4059383);
         addChild(this._namePane);
         addChild(this._bangPane);
         this._namePane.y = 20;
         this._bangPane.y = this._namePane.y + 18;
         this._iconPane = new Sprite();
         addChild(this._iconPane);
         this._iconPane.mouseEnabled = this._iconPane.mouseChildren = false;
         this._iconPane.y = this._namePane.y;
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
      
      public function showHp(param1:Number) : void
      {
         this.percentHp = param1 * 100;
         if(this._crtHideHpBarTimeout != -1)
         {
            clearTimeout(this._crtHideHpBarTimeout);
            this._crtHideHpBarTimeout = -1;
         }
         if(null == this._hpBar)
         {
            this._hpBar = new CommonHpBar();
            addChild(this._hpBar);
         }
         this._hpBar.x = -CommonHpBar.BAR_WIDTH / 2;
         this._hpBar.y = -this.mobBmdHeight - CommonHpBar.BAR_HEIGHT - 2;
         this._namePane.y = 2 + this._namePane.paneHeight;
         this._hpBar.setHp(this.percentHp,100);
         this._crtHideHpBarTimeout = setTimeout(this.hideMobHpBar,10000);
      }
      
      public function isOwnChannel() : Boolean
      {
         var _loc1_:int = int(API.dataCenter.channelId);
         if(_loc1_ == this._spawnInfo.channel)
         {
            return true;
         }
         return false;
      }
      
      override protected function createAnimation() : void
      {
         animation = new FlagSprite();
         addChild(animation);
      }
      
      public function get guildId() : int
      {
         return this._spawnInfo.bang_id;
      }
      
      public function get mobBmdHeight() : Number
      {
         var _loc1_:FlagSprite = this.mAnimation as FlagSprite;
         if(_loc1_)
         {
            return _loc1_.bodyRect.height;
         }
         return 0;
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
      
      public function setIcon(param1:String, param2:int, param3:String) : void
      {
         this._namePane.text = param1 + CN.replaceString(CNCore.CHAR_NAME_FLAG_LEVEL,param2);
         this._bangPane.text = CNCore.CHAR_NAME_FAMILY + param3;
         var _loc4_:MovieClip = PicTool.getJiaHuiPic(this._spawnInfo.flag_style);
         _loc4_.scaleX = _loc4_.scaleY = 18 / 34;
         _loc4_.x = _loc4_.y = 1;
         this._iconPane.addChild(InstanceManager.createInstance("Effect_CharStatus_Kuang") as MovieClip);
         this._iconPane.addChild(_loc4_);
         this._iconPane.y = this._namePane.y + 18;
         this._iconPane.x = -this._iconPane.width / 2;
      }
      
      override public function set currFoothold(param1:Foothold) : void
      {
         super.currFoothold = param1;
         if(param1 != null)
         {
            floor = param1.floor;
         }
      }
   }
}

